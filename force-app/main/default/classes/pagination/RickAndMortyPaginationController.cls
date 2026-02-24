public with sharing class RickAndMortyPaginationController {
    public static final Integer PAGE_SIZE = 10;

    @AuraEnabled(cacheable = true)
    public static PagedResultDTO getCharacters(
        String searchTerm,
        String status, 
        String gender, 
        Integer pageNumber){

            String filtro = getFilter(status, gender, searchTerm);
            
            //Integer quantidadeDeRegistros = [SELECT COUNT(Id) FROM Character__c WHERE :filtro];
            String countQuery = 'SELECT COUNT() FROM Character__c WHERE ' + filtro;
            Integer quantidadeDeRegistros = Database.countQuery(countQuery);
            
            String query = 'SELECT Id,Name FROM Character__c WHERE '+
                            filtro+
                            ' ORDER BY Name ASC'+
                            ' LIMIT '+ PAGE_SIZE+
                            ' OFFSET '+ (pageNumber - 1) * PAGE_SIZE;
            
            List<Character__c> characters = Database.query(query);

            PagedResultDTO pageResult = new PagedResultDTO(
                pageSize = PAGE_SIZE,
                pageNumber = pageNumber,
                totalItemCount = quantidadeDeRegistros,
                records = characters
            );

            return pageResult;
    }

    private static String getFilter(String status, String gender, String searchTerm){
        List<String> filtros = new List<String>();

        if(status.isNotBlank()){
            filtros.add('status__c = :status');
        }
        if(gender.isNotBlank()){
            filtros.add('gender__c = :gender');
        }
        if(searchTerm.isNotBlank()){
            searchTerm = '%'+searchTerm+'%';
            filtros.add('Name LIKE :searchTerm');
        }

        return String.join(filtros, ' AND ');
    }


    public class PagedResultDTO{
        @AuraEnabled public Integer pageSize {get; set;}
        @AuraEnabled public Integer pageNumber {get; set;}
        @AuraEnabled public Integer totalItemCount {get; set;}
        @AuraEnabled public List<Character__c> records {get; set;}
    }
}