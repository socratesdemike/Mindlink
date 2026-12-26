const SUPABASE_URL = "https://llblhfaohbwymyxqyazm.supabase.co";
const SUPABASE_KEY = "sb_publishable_AUKoHYQ3bRVszQFk5bprag_bv9Jva_w";

const message = document.getElementById("message");
const loginMessage = document.getElementById("login-message");
const resetMessage = document.getElementById("reset-message");
const configMissing = !SUPABASE_KEY || SUPABASE_KEY.includes("PASTE_YOUR");
const sdkMissing = !window.supabase?.createClient;

if (configMissing || sdkMissing) {
  const warning = document.getElementById("config-warning");
  if (warning) {
    warning.textContent = configMissing
      ? "Setup required: the Supabase publishable key has not yet been added."
      : "Connection library unavailable. Check your internet connection or try again shortly.";
    warning.hidden = false;
  }
}

const client = configMissing || sdkMissing ? null : window.supabase.createClient(SUPABASE_URL, SUPABASE_KEY);
const say = (node, value) => { if (node) node.textContent = value; };
const friendlyError = (error) => error?.message || "Something went wrong. Please try again.";

document.getElementById("signup-form")?.addEventListener("submit", async (event) => {
  event.preventDefault();
  if (!client) return say(message, "Setup needed: add the Supabase publishable key first.");
  const fullName = document.getElementById("name").value.trim();
  const email = document.getElementById("email").value.trim();
  const password = document.getElementById("password").value;
  if (!fullName) return say(message, "Enter your full name.");
  say(message, "Creating your account…");
  try {
    const { data, error } = await client.auth.signUp({
      email, password,
      options: { data: { full_name: fullName }, emailRedirectTo: new URL("dashboard.html", location.href).href }
    });
    if (error) say(message, friendlyError(error));
    else if (data?.session) location.href = "dashboard.html";
    else say(message, "Account created. Check your email for a confirmation link before signing in.");
  } catch (error) {
    say(message, friendlyError(error));
  }
});

document.getElementById("login-form")?.addEventListener("submit", async (event) => {
  event.preventDefault();
  if (!client) return say(loginMessage, "Setup needed: add the Supabase publishable key first.");
  say(loginMessage, "Signing in…");
  try {
    const { error } = await client.auth.signInWithPassword({
      email: document.getElementById("login-email").value.trim(),
      password: document.getElementById("login-password").value
    });
    if (error) say(loginMessage, friendlyError(error));
    else location.href = "dashboard.html";
  } catch (error) {
    say(loginMessage, friendlyError(error));
  }
});

document.getElementById("reset-form")?.addEventListener("submit", async (event) => {
  event.preventDefault();
  if (!client) return say(resetMessage, "Setup needed: add the Supabase publishable key first.");
  const email = document.getElementById("reset-email").value.trim();
  say(resetMessage, "Sending recovery email…");
  try {
    const { error } = await client.auth.resetPasswordForEmail(email, {
      redirectTo: new URL("auth.html?mode=recovery", location.href).href
    });
    say(resetMessage, error ? friendlyError(error) : "If an account exists for that address, a password-reset email has been sent.");
  } catch (error) {
    say(resetMessage, friendlyError(error));
  }
});

document.getElementById("new-password-form")?.addEventListener("submit", async (event) => {
  event.preventDefault();
  if (!client) return say(resetMessage, "Setup needed: add the Supabase publishable key first.");
  const password = document.getElementById("new-password").value;
  say(resetMessage, "Updating your password…");
  try {
    const { error } = await client.auth.updateUser({ password });
    say(resetMessage, error ? friendlyError(error) : "Password updated. You can now sign in with your new password.");
  } catch (error) {
    say(resetMessage, friendlyError(error));
  }
});

if (new URLSearchParams(location.search).get("mode") === "recovery") {
  const recoverySection = document.getElementById("new-password-section");
  if (recoverySection) recoverySection.hidden = false;
}
