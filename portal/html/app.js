(() => {
  const host = window.location.hostname || "192.168.5.253";
  const serverHint = document.getElementById("server-hint");
  const uiLink = document.getElementById("ui-link");

  if (serverHint) serverHint.textContent = host;
  if (uiLink) {
    uiLink.href = `http://${host}:3070`;
    uiLink.textContent = `http://${host}:3070`;
  }

  document.querySelectorAll(".pack, .btn").forEach((el) => {
    el.addEventListener("click", () => {
      el.classList.add("is-pressed");
      window.setTimeout(() => el.classList.remove("is-pressed"), 220);
    });
  });
})();
