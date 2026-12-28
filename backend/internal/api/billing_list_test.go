package api

import (
	"testing"

	"github.com/google/uuid"

	"pos-platform/backend/internal/database/sqlc"
)

func TestBillSummaryFromRowUsesJoinedLabelsAndPickup(t *testing.T) {
	server := &server{}
	id := uuid.New()
	bill := sqlc.Bill{ID: id, Type: "takeaway", TotalCents: 2500}
	pickup := int32(17)
	orderLabel := "Mesa 5"

	summary := server.billSummaryFromRow(bill, "", &orderLabel, &pickup)
	if summary.TableLabel != "Mesa 5" || summary.PickupNumber == nil || *summary.PickupNumber != 17 {
		t.Fatalf("expected joined order label and pickup, got label=%q pickup=%v", summary.TableLabel, summary.PickupNumber)
	}

	summary = server.billSummaryFromRow(bill, "Mesa 2", &orderLabel, &pickup)
	if summary.TableLabel != "Mesa 2" {
		t.Fatalf("session table label should take precedence, got %q", summary.TableLabel)
	}

	summary = server.billSummaryFromRow(sqlc.Bill{ID: id, Type: "dine_in"}, "", &orderLabel, &pickup)
	if summary.TableLabel != "Mesa 5" || summary.PickupNumber != nil {
		t.Fatalf("dine-in pickup should stay empty and label fallback should apply: label=%q pickup=%v", summary.TableLabel, summary.PickupNumber)
	}
}
