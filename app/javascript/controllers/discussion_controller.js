import { Controller } from "@hotwired/stimulus";

export default class extends Controller {
  static targets = [
    "composer",
    "openButton",
    "form",
    "kind",
    "titleInput",
    "bodyInput",
    "bodyLabel",
  ];

  connect() {
    this.changeKind();

    if (this.formTarget.querySelector("[data-discussion-errors]")) {
      this.openForm();
    }
  }

  openForm() {
    if (!this.composerTarget.open) this.composerTarget.showModal();
    this.openButtonTarget.setAttribute("aria-expanded", "true");
    this.titleInputTarget.focus();
  }

  onCancel(event) {
    event.preventDefault();
    this.cancelForm();
  }

  onClose() {
    this.openButtonTarget.setAttribute("aria-expanded", "false");
    this.openButtonTarget.focus();
  }

  beforeCache() {
    if (this.composerTarget.open) this.cancelForm();
  }

  cancelForm() {
    this.formTarget.reset();

    this.titleInputTarget.value = "";
    this.bodyInputTarget.value = "";

    this.formTarget
      .querySelectorAll("[data-discussion-errors]")
      .forEach((element) => element.remove());

    this.formTarget
      .querySelectorAll('[aria-invalid="true"]')
      .forEach((element) => {
        element.setAttribute("aria-invalid", "false");
      });

    this.changeKind();

    this.composerTarget.close();

    this.openButtonTarget.setAttribute("aria-expanded", "false");
  }

  changeKind() {
    const experience = this.kindTargets.some((input) => {
      return input.checked && input.value === "experience";
    });

    this.bodyLabelTarget.textContent = experience ? "Ваш опыт" : "Ваш вопрос";

    this.bodyInputTarget.placeholder = experience
      ? "Как проходил отбор? Что помогло вам подготовиться?"
      : "Что вы хотите узнать об отборе?";

    this.titleInputTarget.placeholder = experience
      ? "Например, как прошло моё интервью"
      : "Например, сколько проектов нужно в портфолио?";
  }
}
