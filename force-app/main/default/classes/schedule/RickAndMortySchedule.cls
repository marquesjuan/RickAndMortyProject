public with sharing class RickAndMortySchedule implements Schedulable {
    // Removido AllowsCallouts pois o callout será feito na Queueable assíncrona
    
    public void execute(SchedulableContext context) {
        // Boa prática: instanciar dentro do execute para garantir dados frescos
        RickAndMortyQueuable queuableJob = new RickAndMortyQueuable(0);
        System.enqueueJob(queuableJob);
    }
}