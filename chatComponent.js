import { LightningElement } from 'lwc';

export default class ChatComponent extends LightningElement {
    connectedCallback() {
        // Run once after the chat loads
        setTimeout(() => this.moveLeft(), 800);

        // Light observer (safe – NOT infinite loop, NOT heavy)
        const observer = new MutationObserver(() => {
            this.moveLeft();
        });

        observer.observe(document.body, {
            childList: true,
            subtree: true
        });
    }

    moveLeft() {

        // Move launcher button only
        const launcher = document.querySelector('#embeddedMessagingConversationButton');
        if (launcher) {
            launcher.style.position = 'fixed';
            launcher.style.left = '20px';
            launcher.style.bottom = '20px';
            launcher.style.right = 'auto';
            launcher.style.transform = 'none';
            launcher.style.zIndex = '999999';
        }

        // Move minimized button only
        const minimized = document.querySelector('[id^="minimizedButton"]');
        if (minimized) {
            minimized.style.position = 'fixed';
            minimized.style.left = '20px';
            minimized.style.bottom = '20px';
            minimized.style.right = 'auto';
            minimized.style.transform = 'none';
            minimized.style.zIndex = '999999';
        }
    }
}