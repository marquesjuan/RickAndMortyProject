public with sharing class RickAndMortyLocationService {
    public static final String URL_LOCATION = 'https://rickandmortyapi.com/api/location';

    public LocationsDTO getLocations(String nextPage){
        try{ 
            if(nextPage == null || String.isBlank(nextPage)) nextPage = URL_LOCATION;
            
            Http http = new Http();
            HttpRequest request = new HttpRequest();
            request.setEndpoint(nextPage);
            request.setMethod('GET');
            HttpResponse response = http.send(request);
        
            if(response.getStatusCode() == 200){
                LocationsDTO locations = (LocationsDTO) JSON.deserialize(response.getBody(), LocationsDTO.class);
                return locations;
            }else{
                throw new RickAndMortyLocationException('Error al obtener los datos de la API'+response.getStatusCode());
            }
            
        }catch(Exception e){
            throw new RickAndMortyLocationException(e.getMessage());
        }
    }

    public void upsertLocations(List<LocationDTO> locations){
        List<RMLocation__c> locationsToUpsert = new List<RMLocation__c>();

        for(LocationDTO l : locations){
            RMLocation__c location = new RMLocation__c();
            location.externalId__c = l.id;
            location.Name = l.name;
            location.type__c = l.type;
            location.dimension__c = l.dimension;
            location.created__c = l.created;

            locationsToUpsert.add(location);
        }

        //utilizar try catch ou tratar os erros
        try{
        Database.upsert(locationsToUpsert, RMLocation__c.externalId__c, false);
        }catch(Exception e){
            throw new RickAndMortyLocationException(e.getMessage());
        }
    }
    


    public class LocationsDTO{
        public RickAndMortySharedDTO.InfoDTO info {get; set;} 
        public List<LocationDTO> results {get; set;}
    }


    public class LocationDTO{
        public Integer id {get; set;}
        public String name {get; set;}
        public String type {get; set;}
        public String dimension {get; set;}
        public String url {get; set;}
        public Datetime created {get; set;}
    }

    public class RickAndMortyLocationException extends Exception{}
}