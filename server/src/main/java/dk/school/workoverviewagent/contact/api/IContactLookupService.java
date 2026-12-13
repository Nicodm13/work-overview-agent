package dk.school.workoverviewagent.contact.api;

import dk.school.workoverviewagent.contact.Contact;

import java.util.List;

public interface IContactLookupService {

    List<Contact> findContacts(String query);
}
