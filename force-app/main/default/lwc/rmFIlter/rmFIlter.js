import { LightningElement,wire } from 'lwc';
import { getPicklistValues, getObjectInfo } from 'lightning/uiObjectInfoApi';
import CHARACTER__OBJECT from '@salesforce/schema/Character__c';
import STATUS_PICKLIST_FIELD from '@salesforce/schema/Character__c.status__c';
import GENDER_PICKLIST_FIELD from '@salesforce/schema/Character__c.gender__c';

export default class RmFIlter extends LightningElement {

    //dados
    characterRecordTypeId;
    statusPicklistValues;
    genderPicklistValues;
    error;
    statusSelectedValue;
    generoSelectedValue;
    searchText;

    //mensagens
    seErro = 'Valor erro retornado => ';
    seValor = 'Valor retornado => ';


    get flagPicklist(){
        return (this.statusPicklistValues && this.genderPicklistValues);
    }
    
    handleFiltro(event){
        
    }

    //Captura os valores da picklist status__c do objeto Character__c
    @wire(getPicklistValues, {recordTypeId: "$characterRecordTypeId", fieldApiName: STATUS_PICKLIST_FIELD})
    getStatusPickListValues({error,data}){
        if(data){
            this.statusPicklistValues = data.values.map(valor => ({label: valor.label ,value: valor.value}));
            this.error = undefined;

            console.log(this.seValor + JSON.stringify(this.statusPicklistValues));
        }else if(error){
            this.statusPicklistValues = undefined;
            this.error = error;

            console.log(this.seErro + error);
        }

    }

    //Captura os valores da picklist gender__c do objeto Character__c
    @wire(getPicklistValues, {recordTypeId: "$characterRecordTypeId", fieldApiName: GENDER_PICKLIST_FIELD})
    getGenderPicklistValues({error, data}){
        if(data){
            this.genderPicklistValues = data.values.map(valor => ({label: valor.label ,value: valor.value}));
            this.error = undefined;

            console.log(this.seValor + JSON.stringify(this.genderPicklistValues));
        }else if(error){
            this.genderPicklistValues = undefined;
            this.error = error;

            console.log(this.seErro + error);
        }
    }


    @wire(getObjectInfo, {objectApiName : CHARACTER__OBJECT})
    getDefaultRecordType({error,data}){
        if(data){
            this.characterRecordTypeId = data.defaultRecordTypeId;
            this.error = undefined;

            console.log(this.seValor + this.characterRecordTypeId);
        } else if(error){
            this.characterRecordTypeId = undefined;
            this.error = error;


            console.log(this.seErro + this.error);
        }
    }

}