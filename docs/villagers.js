(() => {
  const roster = document.querySelector("#roster");
  const profile = document.querySelector(".profile");
  const related = document.querySelector("#related");
  const find = id => RESIDENTS.find(r => r.id === id) || RESIDENTS[0];
  for (const person of RESIDENTS) {
    const link = document.createElement("a");
    link.href = "?who=" + person.id;
    link.innerHTML = `<img src="${person.portrait}" alt="">${person.name}`;
    roster.append(link);
  }
  function show() {
    const person = find(new URLSearchParams(location.search).get("who"));
    const face = document.querySelector("#face");
    face.src = person.portrait;
    face.alt = person.name;
    document.querySelector("#role").textContent = person.role + (person.preview ? " · 开发预览" : "");
    document.querySelector("#birthday").textContent = person.birthday || "";
    document.querySelector("#birthday").hidden = document.querySelector("#birthday-label").hidden = !person.birthday;
    document.querySelectorAll(".wenjing-sprite,.wenjing-photo,#wenjing-route").forEach(el => el.hidden = person.id !== "wenjing");
    for (const key of ["name", "quote", "story", "spot", "gifts"]) {
      document.getElementById(key).textContent = person[key];
    }
    related.href = "?who=" + person.next;
    related.textContent = "去见见" + find(person.next).name + " →";
    [...roster.children].forEach((link, index) => {
      if (RESIDENTS[index] === person) link.setAttribute("aria-current", "true");
      else link.removeAttribute("aria-current");
    });
  }
  document.querySelector(".album").addEventListener("click", event => {
    const link = event.target.closest("a");
    if (!link || event.ctrlKey || event.metaKey || event.shiftKey || event.altKey) return;
    event.preventDefault();
    if (location.href !== link.href) history.pushState(null, "", link.href);
    show();
    if (profile.getBoundingClientRect().top < 75) profile.scrollIntoView({ block: "start" });
  });
  window.addEventListener("popstate", show);
  show();
})();
