public with sharing class RickAndMortyPaginationController {


    public static getCharacters(
        String searchTerm,
        String status, 
        String gender, 
        String pageNumber,
        Integer tamanhoDeRetorno){

            String filtro = getFilter(status, gender, searchTerm);

    }

    private String getFilter(String status, String gender, String searchTerm){
        List<String> filtros = new List<String>();

        if(status.isNotBlank()){
            filtros.add('status__c = :status');
        }
        if(gender.isNotBlank()){
            filtros.add('gender__c = :gender');
        }
        if(searchTerm.isNotBlank()){
            filtros.add('Name LIKE :searchTerm');
        }

        return String.join(filtros, ' AND ');
    }


    public class PagedResult{
        public Integer pageSize {get; set;}
        public Integer pageNumber {get; set;}
        public Integer totalItemCount {get; set;}
        public List<Character__c> records {get; set;}
    }
}