public with sharing class RickAndMortyEpisodeService {
    public static final String URL_EPISODE = 'https://rickandmortyapi.com/api/episode';

    public EpisodesDTO getEpisodes(String nextPage){
        try{ 
            if(nextPage == null || String.isBlank(nextPage)) nextPage = URL_EPISODE;

            Http http = new Http();
            HttpRequest request = new HttpRequest();
            request.setEndpoint(nextPage);
            request.setMethod('GET');
            HttpResponse response = http.send(request);

            if(response.getStatusCode() == 200){
                EpisodesDTO episodes = (EpisodesDTO) JSON.deserialize(response.getBody(), EpisodesDTO.class);
                return episodes;
            }else{
                throw new RickAndMortyEpisodeException('Erro'+response.getStatusCode());

            }

        }catch(Exception e){
            throw new RickAndMortyEpisodeException(e.getMessage());
        }

    }

    public void upsertEpisodes(List<EpisodeDTO> episodes){
        List<Episode__c> episodesToUpsert = new List<Episode__c>();

        for(EpisodeDTO e : episodes){
            Episode__c episode = new Episode__c();
            episode.externalId__c = e.id;
            episode.Name = e.name;
            episode.episode__c = e.episode;
            episode.created__c = e.created;

            episodesToUpsert.add(episode);
        }

        Database.upsert(episodesToUpsert, Episode__c.externalId__c, false);
    }

    public class EpisodesDTO{
        public RickAndMortySharedDTO.InfoDTO info {get; set;}
        public List<EpisodeDTO> results {get; set;}
    }

    public class EpisodeDTO{
        public Integer id {get; set;}
        public String name {get; set;}
        public String episode {get; set;}
        public String url {get; set;}
        public Datetime created {get; set;}
    }

    public class RickAndMortyEpisodeException extends Exception{}
}