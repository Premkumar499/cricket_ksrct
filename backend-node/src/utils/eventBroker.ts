import { EventEmitter } from 'events';

export interface BroadcastEvent {
  type: string;
  data: unknown;
  timestamp: string;
}

class EventBroker extends EventEmitter {
  publish(type: string, data: unknown) {
    const event: BroadcastEvent = {
      type,
      data,
      timestamp: new Date().toISOString(),
    };
    this.emit('event', event);
  }
}

export const eventBroker = new EventBroker();
eventBroker.setMaxListeners(200);
