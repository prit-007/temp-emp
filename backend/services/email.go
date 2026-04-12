package services

import (
	"bytes"
	"encoding/base64"
	"fmt"
	"net/smtp"
	"strings"
	"time"

	"github.com/employeepro/backend/models"
	apperr "github.com/employeepro/backend/pkg/errors"
)

type EmailService struct {
	emailModel *models.EmailQueueModel
	config     EmailConfig
}

type EmailConfig struct {
	SMTPHost     string
	SMTPPort     int
	SMTPUsername string
	SMTPPassword string
	FromEmail    string
	FromName     string
	UseTLS       bool
}

func NewEmailService(emailModel *models.EmailQueueModel, config EmailConfig) *EmailService {
	return &EmailService{
		emailModel: emailModel,
		config:     config,
	}
}

func (svc *EmailService) QueueEmail(email models.EmailQueue) error {
	if email.FromEmail == "" {
		email.FromEmail = svc.config.FromEmail
	}
	if email.FromName == nil || *email.FromName == "" {
		fromName := svc.config.FromName
		email.FromName = &fromName
	}
	return svc.emailModel.Create(email)
}

func (svc *EmailService) SendEmail(toEmail, toName, subject, body string) error {
	return svc.SendEmailHTML(toEmail, toName, subject, body, "")
}

func (svc *EmailService) SendEmailHTML(toEmail, toName, subject, body, bodyHTML string) error {
	if toName == "" {
		toName = toEmail
	}

	from := svc.config.FromEmail
	if svc.config.FromName != "" {
		from = fmt.Sprintf("%s <%s>", svc.config.FromName, svc.config.FromEmail)
	}

	msg := buildEmail(from, toEmail, toName, subject, body, bodyHTML)

	addr := fmt.Sprintf("%s:%d", svc.config.SMTPHost, svc.config.SMTPPort)

	var auth smtp.Auth
	if svc.config.SMTPUsername != "" {
		auth = smtp.PlainAuth("", svc.config.SMTPUsername, svc.config.SMTPPassword, svc.config.SMTPHost)
	}

	if svc.config.UseTLS {
		err := smtp.SendMail(addr, auth, svc.config.FromEmail, []string{toEmail}, []byte(msg))
		if err != nil {
			return apperr.InternalWrap(err, "failed to send email")
		}
	} else {
		err := smtp.SendMail(addr, auth, svc.config.FromEmail, []string{toEmail}, []byte(msg))
		if err != nil {
			return apperr.InternalWrap(err, "failed to send email")
		}
	}

	return nil
}

func buildEmail(from, toEmail, toName, subject, body, bodyHTML string) string {
	var buf bytes.Buffer

	buf.WriteString(fmt.Sprintf("From: %s\r\n", from))
	buf.WriteString(fmt.Sprintf("To: %s\r\n", toEmail))
	buf.WriteString(fmt.Sprintf("Subject: %s\r\n", subject))
	buf.WriteString("MIME-Version: 1.0\r\n")

	if bodyHTML != "" {
		buf.WriteString("Content-Type: text/html; charset=UTF-8\r\n")
	} else {
		buf.WriteString("Content-Type: text/plain; charset=UTF-8\r\n")
	}

	buf.WriteString("\r\n")

	if bodyHTML != "" {
		combined := `<html><body>` + bodyHTML + `</body></html>`
		encoded := base64.StdEncoding.EncodeToString([]byte(combined))
		buf.WriteString(fmt.Sprintf("Content-Transfer-Encoding: base64\r\n\r\n"))
		buf.WriteString(encoded)
	} else {
		buf.WriteString(body)
	}

	return buf.String()
}

func (svc *EmailService) ProcessQueue(limit int) (int, error) {
	emails, err := svc.emailModel.GetPending(limit)
	if err != nil {
		return 0, apperr.InternalWrap(err, "failed to get pending emails")
	}

	sent := 0
	for _, email := range emails {
		err := svc.SendEmailHTML(email.ToEmail, getString(email.ToName), email.Subject, email.Body, getString(email.BodyHTML))
		if err != nil {
			svc.emailModel.MarkFailed(email.ID, err.Error())
			continue
		}

		err = svc.emailModel.MarkSent(email.ID)
		if err != nil {
			continue
		}
		sent++
	}

	return sent, nil
}

func (svc *EmailService) SendLeaveRequestNotification(email, name string, leaveID, startDate, endDate string) error {
	subject := "Leave Request Submitted"
	body := fmt.Sprintf(`Dear %s,

Your leave request has been submitted successfully.

Leave Details:
- Leave ID: %s
- Start Date: %s
- End Date: %s

Your manager will review and approve/reject your request.

Best Regards,
EmployeePro Team`, name, leaveID, startDate, endDate)

	return svc.SendEmail(email, name, subject, body)
}

func (svc *EmailService) SendLeaveApprovedNotification(email, name, leaveID, startDate, endDate string) error {
	subject := "Leave Request Approved"
	body := fmt.Sprintf(`Dear %s,

Your leave request has been APPROVED.

Leave Details:
- Leave ID: %s
- Start Date: %s
- End Date: %s

Enjoy your leave!

Best Regards,
EmployeePro Team`, name, leaveID, startDate, endDate)

	return svc.SendEmail(email, name, subject, body)
}

func (svc *EmailService) SendLeaveRejectedNotification(email, name, leaveID, reason string) error {
	subject := "Leave Request Rejected"
	body := fmt.Sprintf(`Dear %s,

Your leave request has been REJECTED.

Leave ID: %s
Reason: %s

Please contact your manager for more details.

Best Regards,
EmployeePro Team`, name, leaveID, reason)

	return svc.SendEmail(email, name, subject, body)
}

func (svc *EmailService) SendPasswordResetEmail(email, name, token string) error {
	subject := "Password Reset Request"
	resetURL := fmt.Sprintf("https://employeepro.app/reset-password?token=%s", token)
	body := fmt.Sprintf(`Dear %s,

You requested a password reset. Please use the link below to reset your password:

%s

This link expires in 1 hour.

If you did not request this, please ignore this email.

Best Regards,
EmployeePro Team`, name, resetURL)

	return svc.SendEmail(email, name, subject, body)
}

func (svc *EmailService) SendWelcomeEmail(email, name, companyName string) error {
	subject := "Welcome to EmployeePro"
	body := fmt.Sprintf(`Dear %s,

Welcome to %s!

Your account has been created. You can now log in to EmployeePro to:
- Track your attendance
- Apply for leave
- View your payslips
- And much more!

Get started by downloading the mobile app or visiting our web portal.

Best Regards,
EmployeePro Team`, name, companyName)

	return svc.SendEmail(email, name, subject, body)
}

func getString(ptr *string) string {
	if ptr == nil {
		return ""
	}
	return *ptr
}

func (svc *EmailService) ScheduleEmail(email models.EmailQueue, sendAt time.Time) error {
	scheduled := sendAt.Format("2006-01-02 15:04:05")
	email.ScheduledAt = &scheduled
	return svc.emailModel.Create(email)
}

func (svc *EmailService) SendOvertimeNotification(email, name, date, hours string) error {
	subject := "Overtime Request"
	body := fmt.Sprintf(`Dear %s,

An overtime request has been submitted for your approval.

Details:
- Date: %s
- Hours: %s

Please review and approve/reject in EmployeePro.

Best Regards,
EmployeePro Team`, name, date, hours)

	return svc.SendEmail(email, name, subject, body)
}

func (svc *EmailService) SendPayrollNotification(email, name, period string) error {
	subject := "Payroll Processed"
	body := fmt.Sprintf(`Dear %s,

Your payroll for %s has been processed.

Please login to EmployeePro to view your payslip.

Best Regards,
EmployeePro Team`, name, period)

	return svc.SendEmail(email, name, subject, body)
}

func (svc *EmailService) SendCompanyInvitation(email, recipientName, inviterName, companyName string) error {
	subject := "Invitation to Join " + companyName
	body := fmt.Sprintf(`Dear %s,

%s has invited you to join %s on EmployeePro.

Please use your registered email to sign up and join the company.

Best Regards,
EmployeePro Team`, recipientName, inviterName, companyName)

	return svc.SendEmail(email, recipientName, subject, body)
}

func (svc *EmailService) ValidateEmailConfig() error {
	if svc.config.SMTPHost == "" {
		return apperr.BadRequest("SMTP host not configured")
	}
	if svc.config.SMTPPort == 0 {
		return apperr.BadRequest("SMTP port not configured")
	}
	if svc.config.FromEmail == "" {
		return apperr.BadRequest("From email not configured")
	}
	return nil
}

func ParseEmailList(emails string) []string {
	if strings.TrimSpace(emails) == "" {
		return nil
	}
	return strings.Split(emails, ",")
}
