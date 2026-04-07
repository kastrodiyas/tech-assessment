import { LightningElement, api } from "lwc";

export default class InlineAlert extends LightningElement {
  @api message;

  @api variant = "error";

  get show() {
    return this.message != null && String(this.message).length > 0;
  }

  get alertClass() {
    if (this.variant === "warning") {
      return "slds-notify slds-notify_alert slds-alert_warning slds-m-bottom_small";
    }
    if (this.variant === "success") {
      return "slds-notify slds-notify_alert slds-alert_success slds-m-bottom_small";
    }
    return "slds-notify slds-notify_alert slds-alert_error slds-m-bottom_small";
  }
}
