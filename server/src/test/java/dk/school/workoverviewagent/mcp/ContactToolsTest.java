package dk.school.workoverviewagent.mcp;

import dk.school.workoverviewagent.contact.Contact;
import dk.school.workoverviewagent.contact.api.IContactLookupService;
import org.junit.jupiter.api.Test;

import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.when;

class ContactToolsTest {

    @Test
    void returnsMatchesForTheSuppliedQuery() {
        var service = mock(IContactLookupService.class);
        var contact = new Contact("id", "Alex Smith", "alex@example.test", "alex@example.test", null);
        when(service.findContacts("Alex")).thenReturn(List.of(contact));

        assertThat(new ContactTools(service).findContacts("Alex")).containsExactly(contact);
    }
}
