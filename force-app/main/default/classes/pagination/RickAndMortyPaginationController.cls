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
            
            String query = 'SELECT Id,Name,status__c,specie__c,gender__c,origin__c,type__c,image__c FROM Character__c WHERE '+
                            filtro+
                            ' ORDER BY Name ASC'+
                            ' LIMIT '+ PAGE_SIZE+
                            ' OFFSET '+ (pageNumber - 1) * PAGE_SIZE;
            
            List<Character__c> characters = Database.query(query);

            PagedResultDTO pageResult = new PagedResultDTO(PAGE_SIZE, pageNumber, quantidadeDeRegistros, characters);

            return pageResult;
    }

    @AuraEnabled(cacheable = true)
    public static PagedResultDTO getAllCharacter(Integer pageNumber){
        Integer quantidadeDeRegistro = Database.countQuery('SELECT COUNT() FROM Character__c');
        List<Character__c> personagens = Database.query(
            'SELECT Id,Name,status__c,specie__c,gender__c,origin__c,type__c,image__c FROM Character__c ORDER BY Name ASC LIMIT '+ PAGE_SIZE + ' OFFSET ' + (pageNumber - 1) * PAGE_SIZE
        );

        PagedResultDTO pagina = new PagedResultDTO(PAGE_SIZE, pageNumber, quantidadeDeRegistro, personagens);

        return pagina;
    }

    private static String getFilter(String status, String gender, String searchTerm){
        List<String> filtros = new List<String>();

        if(!String.isBlank(status)){
            filtros.add('status__c = :status');
        }
        if(!String.isBlank(gender)){
            filtros.add('gender__c = :gender');
        }
        if(!String.isBlank(searchTerm)){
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

        public PagedResultDTO(Integer pageSize,Integer pageNumber, Integer totalItemCount, List<Character__c> records){
            this.pageSize = pageSize;
            this.pageNumber = pageNumber;
            this.totalItemCount = totalItemCount;
            this.records = records;
        }
    }
}