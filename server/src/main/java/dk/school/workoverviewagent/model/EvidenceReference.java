package dk.school.workoverviewagent.model;

import java.time.Instant;
import java.util.List;

public record EvidenceReference(
    String id,
    SourceType sourceType,
    String sourceId,
    Instant timestamp,
    String author,
    String title,
    String excerpt,
    List<String> participants) {

    public EvidenceReference {
        participants = participants == null ? List.of() : List.copyOf(participants);
    }
}
