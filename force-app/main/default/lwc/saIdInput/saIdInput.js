import { LightningElement, api } from "lwc";

export default class SaIdInput extends LightningElement {
  @api value = "";

  handleChange(event) {
    const next = event.target.value;
    this.dispatchEvent(
      new CustomEvent("valuechange", {
        detail: { value: next },
        bubbles: false,
        composed: true
      })
    );
  }
}
