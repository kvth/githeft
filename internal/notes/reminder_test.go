package notes

import (
	"testing"
	"time"
)

func TestParseReminder(t *testing.T) {
	for _, c := range []struct {
		in   string
		want Reminder
	}{
		{"2026-12-24 18:30", Reminder{Year: 2026, Month: 12, Day: 24, Hour: 18, Minute: 30}},
		{"2026-12-24", Reminder{Year: 2026, Month: 12, Day: 24, Hour: 9}},
		{"'2026-12-24T07:05:00'", Reminder{Year: 2026, Month: 12, Day: 24, Hour: 7, Minute: 5}},
		{"2026-12-24T07:05:00+01:00", Reminder{Year: 2026, Month: 12, Day: 24, Hour: 7, Minute: 5, HasZone: true, Zone: 3600}},
		{"2026-12-24 08:00 every week", Reminder{Year: 2026, Month: 12, Day: 24, Hour: 8, Every: 1, Unit: UnitWeek}},
		{"2026-12-24 08:00, Every 2 Days", Reminder{Year: 2026, Month: 12, Day: 24, Hour: 8, Every: 2, Unit: UnitDay}},
		{"2026-01-31 every month", Reminder{Year: 2026, Month: 1, Day: 31, Hour: 9, Every: 1, Unit: UnitMonth}},
		{"2026-12-24 yearly", Reminder{Year: 2026, Month: 12, Day: 24, Hour: 9, Every: 1, Unit: UnitYear}},
		{"2026-12-24 07:00 every weekday", Reminder{Year: 2026, Month: 12, Day: 24, Hour: 7, Every: 1, Unit: UnitDay, Weekdays: true}},
		{"2026-12-24 07:00 weekdays", Reminder{Year: 2026, Month: 12, Day: 24, Hour: 7, Every: 1, Unit: UnitDay, Weekdays: true}},
		{"2026-12-24 07:00 every other week", Reminder{Year: 2026, Month: 12, Day: 24, Hour: 7, Every: 2, Unit: UnitWeek}},
		{"2026-12-24 07:00 every 30 minutes", Reminder{Year: 2026, Month: 12, Day: 24, Hour: 7, Every: 30, Unit: UnitMinute}},
		{"2026-12-24 07:00 hourly", Reminder{Year: 2026, Month: 12, Day: 24, Hour: 7, Every: 1, Unit: UnitHour}},
		{"1798149600", Reminder{Year: 2026, Month: 12, Day: 24, Hour: 22, HasZone: true}},
	} {
		got, ok := ParseReminder(c.in)
		c.want.Text = got.Text
		if !ok || got != c.want {
			t.Errorf("ParseReminder(%q) = %+v, %v; want %+v", c.in, got, ok, c.want)
		}
	}
	for _, bad := range []string{"", "tomorrow", "2026-12-24 every fortnight", "2026-13-01", "2026-12-24 every 0 days", "every day"} {
		if r, ok := ParseReminder(bad); ok {
			t.Errorf("ParseReminder(%q) = %+v, want none", bad, r)
		}
	}
}

func TestDescribeReminder(t *testing.T) {
	info := Describe("a.md", "---\nremind: 2026-12-24 10:00 daily\n---\n# A\n", time.Time{}, Options{})
	if info.Reminder == nil || info.Reminder.Hour != 10 || info.Reminder.Unit != UnitDay || info.Reminder.Text != "2026-12-24 10:00 daily" {
		t.Errorf("reminder = %+v", info.Reminder)
	}
	if info := Describe("b.md", "---\nremind: soon\n---\n# B\n", time.Time{}, Options{}); info.Reminder != nil {
		t.Errorf("unreadable reminder = %+v", info.Reminder)
	}
}
