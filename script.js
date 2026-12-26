const interestForm = document.querySelector("#interest-form");
if (interestForm) {
  interestForm.addEventListener("submit", function (event) {
    event.preventDefault();
    const name = document.querySelector("#name")?.value.trim() || "there";
    const interest = document.querySelector("#interest")?.value || "your interests";
    const message = document.querySelector("#message");
    if (message) message.textContent = `Thanks, ${name}. Your interest in ${interest} has been previewed locally; it has not been submitted to MINDLINK.`;
  });
}
