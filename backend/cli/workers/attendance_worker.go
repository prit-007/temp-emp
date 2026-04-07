package workers

import (
	"encoding/json"
	"log"

	"github.com/ThreeDotsLabs/watermill/message"
)

type AttendanceWorker struct{}

func NewAttendanceWorker() *AttendanceWorker {
	return &AttendanceWorker{}
}

func (w *AttendanceWorker) Name() string {
	return "attendance"
}

func (w *AttendanceWorker) Handle(msg *message.Message) error {
	var payload map[string]interface{}
	if err := json.Unmarshal(msg.Payload, &payload); err != nil {
		log.Printf("failed to unmarshal attendance event: %v", err)
		return err
	}

	eventType, _ := payload["event_type"].(string)
	employeeID, _ := payload["employee_id"].(string)
	eventID, _ := payload["event_id"].(string)

	log.Printf("Processing attendance event: type=%s, employee=%s, event_id=%s", eventType, employeeID, eventID)

	switch eventType {
	case "punch_in":
		w.handlePunchIn(payload)
	case "punch_out":
		w.handlePunchOut(payload)
	}

	return nil
}

func (w *AttendanceWorker) handlePunchIn(payload map[string]interface{}) {
	log.Println("Punch in processed by worker")
}

func (w *AttendanceWorker) handlePunchOut(payload map[string]interface{}) {
	log.Println("Punch out processed by worker")
}
