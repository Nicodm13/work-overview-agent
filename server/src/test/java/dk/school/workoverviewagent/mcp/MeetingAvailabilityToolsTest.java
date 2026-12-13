package dk.school.workoverviewagent.mcp;

import dk.school.workoverviewagent.calendar.api.IMeetingAvailabilityService;
import org.junit.jupiter.api.Test;

import java.time.Instant;
import java.util.List;

import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.verify;

class MeetingAvailabilityToolsTest {

    @Test
    void checksAvailabilityForTheAuthenticatedOrganizerAndRequestedAttendees() {
        var service = mock(IMeetingAvailabilityService.class);
        var tools = new MeetingAvailabilityTools(service, () -> "tenant:organizer");
        var attendees = List.of("alex@example.test", "kim@example.test");
        var start = "2026-12-14T08:00:00Z";
        var end = "2026-12-14T12:00:00Z";

        tools.findMeetingTimes(attendees, start, end, 30, "Europe/Copenhagen");

        verify(service).findMeetingTimes(
            "tenant:organizer", attendees, Instant.parse(start), Instant.parse(end), 30, "Europe/Copenhagen");
    }
}
