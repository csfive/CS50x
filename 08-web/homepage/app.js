document.addEventListener("DOMContentLoaded", () => {
    const root = document.documentElement;
    const toggleBtn = document.querySelector("#themeToggle");

    function applyTheme(theme) {
        if (theme === "dark") {
            root.setAttribute("data-theme", "dark");
            root.setAttribute("data-bs-theme", "dark");
            if (toggleBtn) {
                toggleBtn.textContent = "LIGHT";
            }
        } else {
            root.removeAttribute("data-theme");
            root.removeAttribute("data-bs-theme");
            if (toggleBtn) {
                toggleBtn.textContent = "DARK";
            }
        }
    }

    const preset = root.dataset.theme;
    const saved = localStorage.getItem("csfive-theme");
    const systemDark = window.matchMedia && window.matchMedia("(prefers-color-scheme: dark)").matches;
    applyTheme(preset || saved || (systemDark ? "dark" : "light"));

    if (toggleBtn) {
        toggleBtn.addEventListener("click", () => {
            const nextTheme = root.getAttribute("data-theme") === "dark" ? "light" : "dark";
            localStorage.setItem("csfive-theme", nextTheme);
            applyTheme(nextTheme);
        });
    }

    const clockEl = document.querySelector("#liveClock");
    if (clockEl) {
        const updateClock = () => {
            const now = new Date();
            clockEl.textContent = now.toLocaleTimeString([], {
                hour: "2-digit",
                minute: "2-digit",
                second: "2-digit",
                hour12: false,
            });
        };
        updateClock();
        setInterval(updateClock, 1000);
    }

    const filterButtons = document.querySelectorAll(".filter-tab");
    const projectRows = document.querySelectorAll(".editorial-table tbody tr");

    filterButtons.forEach((btn) => {
        btn.addEventListener("click", () => {
            filterButtons.forEach((b) => b.classList.remove("active"));
            btn.classList.add("active");

            const filter = btn.dataset.filter;
            projectRows.forEach((row) => {
                row.hidden = filter !== "all" && row.dataset.category !== filter;
            });
        });
    });

    const noteSearch = document.querySelector("#noteSearch");
    const noteItems = document.querySelectorAll(".note-item");
    if (noteSearch && noteItems.length) {
        noteSearch.addEventListener("input", () => {
            const query = noteSearch.value.trim().toLowerCase();
            noteItems.forEach((item) => {
                const text = item.textContent.toLowerCase();
                item.hidden = query !== "" && !text.includes(query);
            });
        });
    }

    const contactForm = document.querySelector("#contactForm");
    const contactAlert = document.querySelector("#contactAlert");

    if (contactForm && contactAlert) {
        contactForm.addEventListener("submit", (event) => {
            event.preventDefault();
            const name = document.querySelector("#senderName").value.trim();
            const message = document.querySelector("#senderMessage").value.trim();
            if (!name || !message) {
                contactAlert.textContent = "ERR_EMPTY // Please enter both your name and message.";
                contactAlert.classList.remove("d-none");
                return;
            }
            contactAlert.textContent = `MSG_QUEUED // Thanks, ${name}. Static preview logged locally.`;
            contactAlert.classList.remove("d-none");
            contactForm.reset();
        });
    }
});
