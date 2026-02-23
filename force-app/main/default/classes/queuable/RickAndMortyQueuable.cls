public with sharing class RickAndMortyQueuable implements Queueable, Database.AllowsCallouts{
    private RickAndMortyController controller = new RickAndMortyController();
    private Integer counter = 0;

    public RickAndMortyQueuable(Integer counter){
        this.counter = counter;
    }
    
    public void execute(QueueableContext context){
        
        controller.orchestration(counter);
        counter++;
        if(counter < 3){
            System.enqueueJob(new RickAndMortyQueuable(counter),2);
        }
    
    }
}