public with sharing class RickAndMortyController {
    private RickAndMortyLocationService locationService = new RickAndMortyLocationService();
    private RickAndMortyCharacterService characterService = new RickAndMortyCharacterService();
    private RickAndMortyEpisodeService episodeService = new RickAndMortyEpisodeService();

    public enum Methods {LOCATION,EPISODE,CHARACTER}


    public void orchestration(Integer num){
        Methods method = Methods.values()[num];
        switch on method{
            when LOCATION{
                insertLocations();
            }
            when CHARACTER{
                insertCharacters();
            }
            when EPISODE{
                insertEpisodes();
            }
        }
    }
    private void insertLocations(){
        RickAndMortyLocationService.LocationsDTO locations;
        List<RickAndMortyLocationService.LocationDTO> location = new List<RickAndMortyLocationService.LocationDTO>();
        String nextUrl = '';

        do{
            locations = locationService.getLocations(nextUrl);
            location.addAll(locations.results);
            nextUrl = locations.info.next;
        }while(nextUrl != null);

        locationService.upsertLocations(location);
    }

    private void insertEpisodes(){
        RickAndMortyEpisodeService.EpisodesDTO episodes;
        List<RickAndMortyEpisodeService.EpisodeDTO> episode = new List<RickAndMortyEpisodeService.EpisodeDTO>();
        String nextUrl = '';


        do{
            episodes = episodeService.getEpisodes(nextUrl);
            episode.addAll(episodes.results);
            nextUrl = episodes.info.next;
            
        }while(nextUrl != null);

        episodeService.upsertEpisodes(episode);
    }

    private void insertCharacters(){
        RickAndMortyCharacterService.CharactersDTO characters;
        List<RickAndMortyCharacterService.CharacterDTO> character = new List<RickAndMortyCharacterService.CharacterDTO>();
        String nextUrl = '';
        Integer count = 0;

        do{
            characters = characterService.getCharacters(nextUrl);
            character.addAll(characters.results);
            nextUrl = characters.info.next;
            count++;
        }while(nextUrl != null);
        
        characterService.upsertCharacters(character);
    }
}