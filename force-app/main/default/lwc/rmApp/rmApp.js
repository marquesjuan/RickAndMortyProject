import { LightningElement } from 'lwc';
import  getAllCharacter from '@salesforce/apex/RickAndMortyPaginationController.getAllCharacter';

export default class RmApp extends LightningElement {

    personagens;

    connectedCallback(){
        this.getAllPersonagens();
    }

    
    getAllPersonagens(){
        getAllCharacter({pageNumber : 1})
            .then(result => {
                this.personagens = result.records;
                
            })
            .catch(error => {
                console.log(error);
            });
    }
}