public with sharing class RickAndMortyCharacterService {
    public static final String URL_CHARACTER = 'https://rickandmortyapi.com/api/character';


    public CharactersDTO getCharacters(String nextPage){
        try{ 
            if(nextPage == null || String.isBlank(nextPage)) nextPage = URL_CHARACTER;

            Http http = new Http();
            HttpRequest request = new HttpRequest();
            request.setEndpoint(nextPage);
            request.setMethod('GET');
            HttpResponse response = http.send(request);

            if(response.getStatusCode() == 200){
                CharactersDTO characters = (CharactersDTO) JSON.deserialize(response.getBody(), CharactersDTO.class);
                return characters;
            }else{
                throw new RickAndMortyCharacterException('Error al obtener los datos de la API'+response.getStatusCode());

            }

        }catch(Exception e){
            throw new RickAndMortyCharacterException(e.getMessage());
        }
    }


    public void upsertCharacters(List<CharacterDTO> characters){
        List<Character__c> upsertCharacters = new List<Character__c>();
        List<Character_Episode__c> upsertCharacterEpisode = new List<Character_Episode__c>();

        for(CharacterDTO c : characters){
            Character__c character = new Character__c();
            character.externalId__c = c.id;
            character.Name = c.name;
            character.status__c = c.status;
            character.specie__c = c.species;
            character.type__c = c.type;
            character.gender__c = c.gender;
            
            if(!String.isBlank(c.origin.url.substringAfterLast('/'))){
                character.origin__r = new RMLocation__c(
                    externalId__c = Integer.valueOf(
                     c.origin.url.substringAfterLast('/'))
                 );
            }

            if(!String.isBlank(c.location.url.substringAfterLast('/'))){
                character.location__r = new RMLocation__c(
                    externalId__c = Integer.valueOf(
                        c.location.url.substringAfterLast('/')
                )
            );
            }
            
            /*
            character.origin__r = new RMLocation__c(
                externalId__c = 1
            );
            character.location__r = new RMLocation__c(
                externalId__c = 1
            );
            */

            character.image__c = c.image;
            character.created__c = c.created;

            upsertCharacters.add(character);
            upsertCharacterEpisode.addAll(getCharacterEpisodeObject(c.id,c.episode));
        }

        Database.upsert(upsertCharacters, Character__c.externalId__c, false);
        Database.upsert(upsertCharacterEpisode, Character_Episode__c.externalId__c, false);
    }

    //helper
    private List<Character_Episode__c> getCharacterEpisodeObject(Integer charExternalId, String[] episodes){
        List<Character_Episode__c> characterEpisode = new List<Character_Episode__c>();
        
        for(String ep : episodes){

            Character_Episode__c episode = new Character_Episode__c();

            episode.externalId__c = charExternalId + '_' + ep.substringAfterLast('/');
            episode.Character__r = new Character__c(
                externalId__c = charExternalId
            );   
            episode.Episode__r = new Episode__c(
                externalId__c = Integer.valueOf(
                    ep.substringAfterLast('/'))
            );

            characterEpisode.add(episode);
        }

        return characterEpisode;
    }


    //Mapeamento de dados
    public class CharactersDTO{
        public RickAndMortySharedDTO.InfoDTO info {get; set;}
        public List<CharacterDTO> results {get; set;}
    }


    public class CharacterDTO{
        public Integer id {get; set;}
        public String name {get; set;}
        public String status {get; set;}
        public String species {get; set;}
        public String type {get; set;}
        public String gender {get; set;}
        public OriginDTO origin {get; set;}
        public LocationDTO location {get; set;}
        public String image {get; set;}
        public String url {get; set;}
        public List<String> episode{get; set;}
        public Datetime created {get; set;}
    }

    public class OriginDTO{
        public String name {get; set;}
        public String url {get; set;}
    }

    public class LocationDTO {
        public String name {get; set;}
        public String url {get; set;}
    }

    public class RickAndMortyCharacterException extends Exception{}
}