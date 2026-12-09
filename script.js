
// ========================================
// SOFIA ALVES — PROFESSIONAL PORTFOLIO
// ========================================

document.addEventListener("DOMContentLoaded", function () {

    // 1. PROJECT FILTERING

    const projectsSection = document.querySelector("#projects");
    const projectsGrid = document.querySelector(".projects-grid");
    const projectCards = document.querySelectorAll(".project-card");

    if (projectsSection && projectsGrid && projectCards.length) {

        const technologies = ["All", "Power BI", "Excel", "SQL"];

        const filterContainer = document.createElement("div");

        filterContainer.style.cssText = `
            display: flex;
            flex-wrap: wrap;
            gap: 10px;
            margin-top: 25px;
            margin-bottom: 20px;
        `;

        technologies.forEach(function (technology) {

            const button = document.createElement("button");

            button.textContent = technology;
            button.type = "button";
            button.dataset.filter = technology;
            button.setAttribute(
                "aria-pressed",
                String(technology === "All")
            );

            button.style.cssText = `
                padding: 9px 20px;
                border: 1px solid #DCE4EC;
                border-radius: 6px;
                background: #FFFFFF;
                color: #14283F;
                font-size: 13px;
                font-weight: 600;
                cursor: pointer;
                transition: all 0.3s ease;
            `;

            if (technology === "All") {
                button.style.background = "#14283F";
                button.style.color = "#FFFFFF";
            }

            filterContainer.appendChild(button);

        });

        projectsSection.insertBefore(
            filterContainer,
            projectsGrid
        );

        const emptyMessage = document.createElement("p");

        emptyMessage.textContent =
            "No projects available in this category yet.";

        emptyMessage.setAttribute("role", "status");
        emptyMessage.style.cssText = `
            display: none;
            color: #64748B;
            padding: 20px 0;
        `;

        projectsGrid.after(emptyMessage);

        const filterButtons =
            filterContainer.querySelectorAll("button");

        filterButtons.forEach(function (button) {

            button.addEventListener("click", function () {

                const selected = button.dataset.filter;

                filterButtons.forEach(function (item) {

                    item.style.background = "#FFFFFF";
                    item.style.color = "#14283F";
                    item.setAttribute("aria-pressed", "false");

                });

                button.style.background = "#14283F";
                button.style.color = "#FFFFFF";
                button.setAttribute("aria-pressed", "true");

                let visibleProjects = 0;

                projectCards.forEach(function (card) {

                    const tags = Array.from(
                        card.querySelectorAll(".tags span")
                    ).map(function (tag) {
                        return tag.textContent.trim();
                    });

                    if (
                        selected === "All" ||
                        tags.includes(selected)
                    ) {

                        card.style.display = "flex";
                        visibleProjects++;

                    } else {

                        card.style.display = "none";

                    }

                });

                emptyMessage.style.display =
                    visibleProjects === 0 ? "block" : "none";

            });

        });

    }


    // 2. ACTIVE NAVIGATION

    const sections = document.querySelectorAll("main section[id]");
    const navigationLinks = document.querySelectorAll(".nav-links a");

    function updateNavigation() {

        let currentSection = "home";

        const header = document.querySelector("header");

        const offset = header
            ? header.offsetHeight + 40
            : 140;

        sections.forEach(function (section) {

            const sectionTop =
                section.getBoundingClientRect().top;

            if (sectionTop <= offset) {

                currentSection =
                    section.getAttribute("id");

            }

        });

        navigationLinks.forEach(function (link) {

            const active =
                link.getAttribute("href") ===
                "#" + currentSection;

            link.style.color =
                active ? "#356B92" : "";

            link.style.fontWeight =
                active ? "700" : "500";

            if (active) {

                link.setAttribute("aria-current", "location");

            } else {

                link.removeAttribute("aria-current");

            }

        });

    }


    // 3. BACK TO TOP BUTTON

    const backToTop = document.createElement("button");

    backToTop.innerHTML = "&#8593;";
    backToTop.type = "button";

    backToTop.setAttribute(
        "aria-label",
        "Back to top"
    );

    backToTop.title = "Back to top";

    backToTop.style.cssText = `
        position: fixed;
        bottom: 30px;
        right: 30px;
        width: 48px;
        height: 48px;
        border: none;
        border-radius: 50%;
        background: #14283F;
        color: #FFFFFF;
        font-size: 24px;
        cursor: pointer;
        display: none;
        z-index: 999;
        box-shadow: 0 5px 20px rgba(20,40,63,0.2);
    `;

    document.body.appendChild(backToTop);

    const reducedMotion = window.matchMedia(
        "(prefers-reduced-motion: reduce)"
    ).matches;

    backToTop.addEventListener("click", function () {

        window.scrollTo({
            top: 0,
            behavior: reducedMotion ? "instant" : "smooth"
        });

    });


    // 4. PROJECT EXPANSION

    const projectDetails =
        document.querySelectorAll(".project-card details");

    projectDetails.forEach(function (detail) {

        detail.addEventListener("toggle", function () {

            if (detail.open) {

                projectDetails.forEach(function (otherDetail) {

                    if (otherDetail !== detail) {

                        otherDetail.open = false;

                    }

                });

            }

        });

    });


    // 5. SCROLL ANIMATIONS

    const animatedElements = document.querySelectorAll(
        ".skill-card, .project-card, .education-card"
    );

    if (
        "IntersectionObserver" in window &&
        !reducedMotion
    ) {

        const observer = new IntersectionObserver(

            function (entries) {

                entries.forEach(function (entry) {

                    if (entry.isIntersecting) {

                        entry.target.animate(
                            [
                                {
                                    opacity: 0,
                                    translate: "0 15px"
                                },
                                {
                                    opacity: 1,
                                    translate: "0 0"
                                }
                            ],
                            {
                                duration: 450,
                                easing: "ease-out"
                            }
                        );

                        observer.unobserve(entry.target);

                    }

                });

            },

            {
                threshold: 0.1
            }

        );

        animatedElements.forEach(function (element) {

            observer.observe(element);

        });

    }


    // 6. DYNAMIC FOOTER

    const footer = document.querySelector("footer p");

    if (footer) {

        const currentYear = new Date().getFullYear();

        footer.textContent =
            "© " + currentYear +
            " Sofia Alves | Professional Portfolio";

    }


    // 7. SCROLL EVENT

    function handleScroll() {

        updateNavigation();

        backToTop.style.display =
            window.scrollY > 400 ? "block" : "none";

    }

    window.addEventListener(
        "scroll",
        handleScroll,
        { passive: true }
    );

    handleScroll();

});
