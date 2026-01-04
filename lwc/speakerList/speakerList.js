import { LightningElement, api, wire } from 'lwc';
import { publish, MessageContext } from 'lightning/messageService';
import SPEAKER_SELECTED from '@salesforce/messageChannel/SpeakerSelectedV3__c';

export default class SpeakerList extends LightningElement {
    @api speakers;
    @api hasSearched;

    columns = [
        { label: 'Name', fieldName: 'Name' },
        { label: 'Email', fieldName: 'Email__c' },
        { label: 'Speciality', fieldName: 'Speciality_c__c' },
        {
            type: 'button',
            typeAttributes: {
                label: 'Book Session',
                name: 'book'
            }
        }
    ];

    @wire(MessageContext)
    messageContext;

    handleRowAction(event) {
        publish(this.messageContext, SPEAKER_SELECTED, {
            speakerId: event.detail.row.Id
        });
    }
}