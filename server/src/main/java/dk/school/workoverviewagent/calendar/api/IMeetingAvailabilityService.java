package dk.school.workoverviewagent.calendar.api;

import dk.school.workoverviewagent.calendar.contract.MeetingAvailabilityResponse;

import java.time.Instant;
import java.util.List;

public interface IMeetingAvailabilityService {

    MeetingAvailabilityResponse findMeetingTimes(
        String ownerId,
        List<String> attendeeQueries,
        Instant searchStartsAt,
        Instant searchEndsAt,
        int meetingDurationMinutes,
        String requestedTimeZone);
}
