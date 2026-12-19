document.querySelector("#interest-form").addEventListener("submit", function(event) {
  event.preventDefault();

  const name = document.querySelector("#name").value.trim();
  const interest = document.querySelector("#interest").value;

  document.querySelector("#message").textContent =
    `Thanks, ${name}. Your interest in ${interest} has been previewed.`;
});
