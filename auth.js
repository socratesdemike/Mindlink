const SUPABASE_URL = "https://llblhfaohbwymyxqyazm.supabase.co";
const SUPABASE_KEY = "sb_publishable_AUKoHYQ3bRVszQFk5bprag_bv9Jva_w";

const message = document.getElementById("message");
const loginMessage = document.getElementById("login-message");
const resetMessage = document.getElementById("reset-message");
const configMissing = !SUPABASE_KEY || SUPABASE_KEY.includes("PASTE_YOUR");

if (configMissing) {
  const warning = document.getElementById("config-warning");
  if (warning) warning.hidden = false;
}

const client = configMissing ? null : window.supabase.createClient(SUPABASE_URL, SUPABASE_KEY);
const say = (node, text) => { if (node) node.textContent = text; };

document.getElementById("signup-form")?.addEventListener("submit", async (event) => {
  event.preventDefault();
  if (!client) return say(message, "Setup needed: add your Supabase publishable key in auth.js first.");
  const fullName = document.getElementById("name").value.trim();
  const email = document.getElementById("email").value.trim();
  const password = document.getElementById("password").value;
  say(message, "Creating your account…");
  const { error } = await client.auth.signUp({
    email, password,
    options: { data: { full_name: fullName }, emailRedirectTo: new URL("dashboard.html", location.href).href }
  });
  say(message, error ? error.message : "Account request received. Check your email and confirm your address before signing in.");
});

document.getElementById("login-form")?.addEventListener("submit", async (event) => {
  event.preventDefault();
  if (!client) return say(loginMessage, "Setup needed: add your Supabase publishable key in auth.js first.");
  say(loginMessage, "Signing in…");
  const { error } = await client.auth.signInWithPassword({
    email: document.getElementById("login-email").value.trim(),
    password: document.getElementById("login-password").value
  });
  if (error) say(loginMessage, error.message);
  else location.href = "dashboard.html";
});

document.getElementById("reset-form")?.addEventListener("submit", async (event) => {
  event.preventDefault();
  if (!client) return say(resetMessage, "Setup needed: add your Supabase publishable key in auth.js first.");
  const email = document.getElementById("reset-email").value.trim();
  say(resetMessage, "Sending recovery email…");
  const { error } = await client.auth.resetPasswordForEmail(email, {
    redirectTo: new URL("auth.html?mode=recovery", location.href).href
  });
  say(resetMessage, error ? error.message : "If an account exists for that address, a password-reset email has been sent.");
});

document.getElementById("new-password-form")?.addEventListener("submit", async (event) => {
  event.preventDefault();
  if (!client) return say(resetMessage, "Setup needed: add your Supabase publishable key in auth.js first.");
  const password = document.getElementById("new-password").value;
  const { error } = await client.auth.updateUser({ password });
  say(resetMessage, error ? error.message : "Password updated. You can now sign in.");
});

if (new URLSearchParams(location.search).get("mode") === "recovery") {
  document.getElementById("new-password-section").hidden = false;
}
