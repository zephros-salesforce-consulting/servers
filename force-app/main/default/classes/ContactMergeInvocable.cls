public class ContactMergeInvocable {

    @InvocableMethod(label='Merge Contacts' description='Merges two contacts, keeping master record and deleting duplicate')
    public static List<MergeResult> mergeContacts(List<MergeRequest> requests) {
        List<MergeResult> results = new List<MergeResult>();

        for(MergeRequest req : requests) {
            MergeResult result = new MergeResult();

            try {
                // Validate inputs
                if(req.masterContact == null || req.masterContact.Id == null) {
                    result.success = false;
                    result.errorMessage = 'Master contact is required and must have an ID';
                    results.add(result);
                    continue;
                }

                if(req.duplicateContact == null || req.duplicateContact.Id == null) {
                    result.success = false;
                    result.errorMessage = 'Duplicate contact is required and must have an ID';
                    results.add(result);
                    continue;
                }

                if(req.masterContact.Id == req.duplicateContact.Id) {
                    result.success = false;
                    result.errorMessage = 'Cannot merge a contact with itself';
                    results.add(result);
                    continue;
                }

                // Execute merge - masterContact is kept, duplicateContact is deleted
                Database.merge(req.masterContact, req.duplicateContact);

                result.success = true;
                result.masterContactId = req.masterContact.Id;
                result.mergedContactId = req.duplicateContact.Id;
                result.message = 'Contacts merged successfully';

            } catch(DmlException e) {
                result.success = false;
                result.errorMessage = 'DML Error: ' + e.getMessage();
                result.dmlErrorCode = e.getDmlStatusCode(0) != null ? String.valueOf(e.getDmlStatusCode(0)) : 'UNKNOWN';
            } catch(Exception e) {
                result.success = false;
                result.errorMessage = 'Error: ' + e.getMessage();
            }

            results.add(result);
        }

        return results;
    }

    public class MergeRequest {

        @InvocableVariable(required=true label='Master Contact' description='The contact record that will be kept')
        public Contact masterContact;

        @InvocableVariable(required=true label='Duplicate Contact' description='The contact record that will be merged and deleted')
        public Contact duplicateContact;
    }

    public class MergeResult {

        @InvocableVariable(label='Success' description='Whether the merge was successful')
        public Boolean success;

        @InvocableVariable(label='Master Contact ID' description='ID of the master contact that was kept')
        public String masterContactId;

        @InvocableVariable(label='Merged Contact ID' description='ID of the contact that was merged/deleted')
        public String mergedContactId;

        @InvocableVariable(label='Message' description='Success message')
        public String message;

        @InvocableVariable(label='Error Message' description='Error message if merge failed')
        public String errorMessage;

        @InvocableVariable(label='DML Error Code' description='DML error code if applicable')
        public String dmlErrorCode;
    }
}
