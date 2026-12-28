package notes

import (
	"regexp"
	"strconv"
	"strings"
	"time"
)

// RemindKey is the front matter key of a note's reminder.
const RemindKey = "remind"

// Reminder is when a note reminds, front matter
// "remind: 2026-12-24 09:00 every week": a date and time as written,
// on the clock of the device that rings unless the date names its zone,
// and how often it repeats. The device works out the times it rings.
type Reminder struct {
	// Text is the value as written.
	Text   string `json:"text"`
	Year   int    `json:"year"`
	Month  int    `json:"month"`
	Day    int    `json:"day"`
	Hour   int    `json:"hour"`
	Minute int    `json:"minute"`
	// HasZone tells that the date names its zone, Zone being its offset
	// from UTC in seconds.
	HasZone bool `json:"hasZone"`
	Zone    int  `json:"zone"`
	// Every is how many Units lie between two reminders; 0 for once.
	Every int    `json:"every"`
	Unit  string `json:"unit"`
	// Weekdays repeats daily, Monday to Friday only.
	Weekdays bool `json:"weekdays"`
}

// Units a reminder repeats in.
const (
	UnitMinute = "minute"
	UnitHour   = "hour"
	UnitDay    = "day"
	UnitWeek   = "week"
	UnitMonth  = "month"
	UnitYear   = "year"
)

// reminderLayouts are the dates a reminder takes, with or without a zone.
var reminderLayouts = []string{
	"2006-01-02 15:04",
	"2006-01-02T15:04",
	"2006-01-02 15:04:05",
	"2006-01-02T15:04:05",
	"2006-01-02T15:04:05.999999999",
	"2006-01-02",
	time.RFC3339,
	time.RFC3339Nano,
	"2006-01-02T15:04Z07:00",
	"2006-01-02 15:04Z07:00",
	"2006-01-02 15:04 Z07:00",
	"2006-01-02 15:04:05Z07:00",
	"2006-01-02 15:04:05 Z07:00",
}

var (
	// everyRule is "every 2 weeks", "every day", "every weekday".
	everyRule = regexp.MustCompile(`^every\s+(?:(\d+)\s+|other\s+)?([a-z]+?)s?$`)
	// repeatAt finds where the date ends and the repeating starts.
	repeatAt = regexp.MustCompile(`(?i)[\s,]+(every\s.*|daily|weekly|monthly|yearly|annually|hourly|weekdays)\s*$`)
)

// ParseReminder reads a "remind" value: a date (at 09:00 when it has no
// time), optionally followed by how often it repeats: daily, weekly,
// monthly, yearly, hourly, weekdays, "every 2 weeks", "every other day",
// "every weekday".
func ParseReminder(s string) (Reminder, bool) {
	s = strings.TrimSpace(strings.Trim(strings.TrimSpace(s), `"'`))
	r := Reminder{Text: s}
	date := s
	if m := repeatAt.FindStringSubmatchIndex(s); m != nil {
		date = s[:m[0]]
		if !r.setRepeat(strings.ToLower(strings.Join(strings.Fields(s[m[2]:m[3]]), " "))) {
			return Reminder{}, false
		}
	}
	date = strings.TrimSpace(date)
	for _, layout := range reminderLayouts {
		t, err := time.Parse(layout, date)
		if err != nil {
			continue
		}
		r.Year, r.Month, r.Day = t.Year(), int(t.Month()), t.Day()
		r.Hour, r.Minute = t.Hour(), t.Minute()
		if layout == "2006-01-02" {
			r.Hour = 9
		}
		if strings.Contains(layout, "Z07") {
			_, r.Zone = t.Zone()
			r.HasZone = true
		}
		return r, true
	}
	// A Unix timestamp, as other front matter dates may be.
	if t, layout, ok := ParseTime(date); ok && strings.HasPrefix(layout, "unix") {
		t = t.UTC()
		r.Year, r.Month, r.Day = t.Year(), int(t.Month()), t.Day()
		r.Hour, r.Minute = t.Hour(), t.Minute()
		r.HasZone = true
		return r, true
	}
	return Reminder{}, false
}

func (r *Reminder) setRepeat(rule string) bool {
	switch rule {
	case "hourly":
		r.Every, r.Unit = 1, UnitHour
	case "daily":
		r.Every, r.Unit = 1, UnitDay
	case "weekly":
		r.Every, r.Unit = 1, UnitWeek
	case "monthly":
		r.Every, r.Unit = 1, UnitMonth
	case "yearly", "annually":
		r.Every, r.Unit = 1, UnitYear
	case "weekdays", "every weekday":
		r.Every, r.Unit, r.Weekdays = 1, UnitDay, true
	default:
		m := everyRule.FindStringSubmatch(rule)
		if m == nil {
			return false
		}
		r.Every = 1
		if strings.Contains(rule, " other ") {
			r.Every = 2
		}
		if m[1] != "" {
			n, err := strconv.Atoi(m[1])
			if err != nil || n < 1 || n > 10000 {
				return false
			}
			r.Every = n
		}
		switch m[2] {
		case "min", "minute":
			r.Unit = UnitMinute
		case "hour":
			r.Unit = UnitHour
		case "day":
			r.Unit = UnitDay
		case "week":
			r.Unit = UnitWeek
		case "month":
			r.Unit = UnitMonth
		case "year":
			r.Unit = UnitYear
		default:
			return false
		}
	}
	return true
}

// Reminder returns the note's reminder, if it has one that can be read.
func (d Doc) Reminder() (Reminder, bool) { return fields(d.Values()).reminder() }

func (f fields) reminder() (Reminder, bool) {
	v, ok := f.get(RemindKey)
	if !ok || strings.TrimSpace(v) == "" {
		return Reminder{}, false
	}
	return ParseReminder(v)
}
