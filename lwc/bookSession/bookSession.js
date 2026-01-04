import { LightningElement, wire } from 'lwc';
import { subscribe, unsubscribe, MessageContext } from 'lightning/messageService';
import SPEAKER_SELECTED from '@salesforce/messageChannel/SpeakerSelectedV3__c';
import isSpeakerAvailable from '@salesforce/apex/SpeakerController.isSpeakerAvailable';
import createAssignment from '@salesforce/apex/SpeakerController.createAssignment';
import getSessionsByDate from '@salesforce/apex/SpeakerController.getSessionsByDate';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class BookSession extends LightningElement {
    speakerId;
    selectedDate;
    disableButton = true;
    subscription;
    sessionOptions = [];
    selectedSessionId;

    minDate = new Date().toISOString().split('T')[0];

    @wire(MessageContext)
    messageContext;

    connectedCallback() {
        this.subscription = subscribe(
            this.messageContext,
            SPEAKER_SELECTED,
            (message) => {
                this.speakerId = message.speakerId;
                this.disableButton = true;
            }
        );
    }

    disconnectedCallback() {
        unsubscribe(this.subscription);
        this.subscription = null;
    }

    handleDateChange(event) {
        this.selectedDate = event.target.value;
    this.disableButton = true;
    this.sessionOptions = [];
    this.selectedSessionId = null;

    if (!this.speakerId) {
        this.showToast('Error', 'Please select a speaker first', 'error');
        return;
    }

    // Load sessions for selected date
    getSessionsByDate({ sessionDate: this.selectedDate })
        .then(result => {
            this.sessionOptions = result.map(session => ({
                label: session.Name,
                value: session.Id
            }));
        });
   
    }

    handleSessionChange(event) {
    this.selectedSessionId = event.target.value;
    this.disableButton = false;
}


    handleCreate() {
        if (!this.selectedSessionId) {
        this.showToast('Error', 'Please select a session', 'error');
        return;
    }

    createAssignment({
        speakerId: this.speakerId,
        sessionId: this.selectedSessionId
    })
    .then(() => {
        this.showToast(
            'Success',
            'Session booked successfully',
            'success'
        );
        this.disableButton = true;
    })
    .catch(error => {
        this.showToast(
            'Error',
            error.body.message,
            'error'
        );
    });
}
showToast(title, message, variant) {
        this.dispatchEvent(
            new ShowToastEvent({
                title,
                message,
                variant
            })
        );
    }
}