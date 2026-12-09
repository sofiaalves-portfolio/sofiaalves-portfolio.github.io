
// SOFIA ALVES — PROFESSIONAL PORTFOLIO

document.addEventListener("DOMContentLoaded", () => {

    // 1. LIGHT AND DARK MODE

    const themeButton = document.querySelector("#theme");

    let savedTheme = "light";

    try {
        savedTheme = localStorage.getItem("portfolio-theme")
            || "light";
    } catch (error) {}

    function setTheme(theme) {

        document.documentElement.dataset.theme = theme;

        themeButton.textContent =
            theme === "dark" ? "☀" : "☾";

        themeButton.setAttribute(
            "aria-label",
            theme === "dark"
                ? "Switch to light mode"
                : "Switch to dark mode"
        );

        try {
            localStorage.setItem("portfolio-theme", theme);
        } catch (error) {}

    }

    setTheme(savedTheme);

    themeButton.addEventListener("click", () => {

        const currentTheme =
            document.documentElement.dataset.theme;

        setTheme(
            currentTheme === "dark" ? "light" : "dark"
        );

    });


    // 2. MOBILE NAVIGATION

    const menuButton = document.querySelector("#menu");
    const navlinks = document.querySelector("#navlinks");

    menuButton.addEventListener("click", () => {

        const isOpen = navlinks.classList.toggle("open");

        menuButton.setAttribute(
            "aria-expanded",
            String(isOpen)
        );

    });

    navlinks.querySelectorAll("a").forEach(link => {

        link.addEventListener("click", () => {

            navlinks.classList.remove("open");

            menuButton.setAttribute(
                "aria-expanded",
                "false"
            );

        });

    });


    // 3. PROJECT FILTERING

    const filters = document.querySelectorAll(
        ".filters button"
    );

    const projects = document.querySelectorAll(".project");

    filters.forEach(button => {

        button.addEventListener("click", () => {

            const selected = button.dataset.filter;

            filters.forEach(item => {

                item.setAttribute(
                    "aria-pressed",
                    String(item === button)
                );

            });

            projects.forEach(project => {

                project.hidden = !(
                    selected === "all" ||
                    project.dataset.tech === selected
                );

            });

        });

    });


    // 4. PROJECT CASE STUDIES

    const caseStudies = {

        procurement: {

            title: "Procurement Performance Analysis",

            category: "PROCUREMENT ANALYTICS",

            tools: ["Power BI", "DAX", "Power Query"],

            overview:
                "A business intelligence project focused on " +
                "understanding purchasing expenditure, supplier " +
                "performance and procurement efficiency.",

            objectives: [

                "Monitor procurement expenditure.",

                "Identify purchasing trends over time.",

                "Compare supplier performance.",

                "Support procurement-related decision-making."

            ],

            approach: [

                "Prepare and organise procurement data.",

                "Develop relevant performance indicators.",

                "Create analytical dashboards in Power BI.",

                "Explore purchasing and supplier patterns."

            ],

            indicators: [

                "Total Spend",

                "Purchase Order Volume",

                "Supplier Performance",

                "Expenditure Trends"

            ]

        },

        diabetes: {

            title: "Diabetes Risk Factor Analysis",

            category: "HEALTHCARE ANALYTICS",

            tools: ["Power BI", "DAX", "Data Analysis"],

            overview:
                "An exploratory data analysis project examining " +
                "the association between diabetes prevalence " +
                "and selected health indicators.",

            objectives: [

                "Explore diabetes prevalence.",

                "Compare demographic and health-related groups.",

                "Analyse glucose and BMI distributions.",

                "Identify patterns within the dataset."

            ],

            approach: [

                "Organise and prepare healthcare data.",

                "Create analytical categories and DAX measures.",

                "Develop interactive visualisations.",

                "Explore relationships using a decomposition tree."

            ],

            indicators: [

                "Diabetes Rate",

                "Glucose Groups",

                "BMI Groups",

                "Age Groups"

            ]

        },

        service: {

            title: "Technical Service Performance Analysis",

            category: "OPERATIONS ANALYTICS",

            tools: ["Excel", "Pivot Tables", "Dashboards"],

            overview:
                "An operational analysis project focused on " +
                "technical assistance requests and customer demand.",

            objectives: [

                "Identify customers with the most assistance requests.",

                "Compare demand across operational branches.",

                "Monitor assistance volumes.",

                "Support operational planning."

            ],

            approach: [

                "Prepare and organise assistance records.",

                "Create pivot tables and performance indicators.",

                "Develop an interactive Excel dashboard.",

                "Analyse customer and branch-level demand."

            ],

            indicators: [

                "Total Assistance Requests",

                "Number of Customers",

                "Requests by Branch",

                "Customer Demand"

            ]

        }

    };


    // 5. CASE STUDY WINDOW

    const dialog = document.querySelector("#case");
    const casebody = document.querySelector("#casebody");
    const closeButton = document.querySelector("#close");

    function createList(items) {

        return "<ul>" +
            items.map(item => "<li>" + item + "</li>").join("") +
            "</ul>";

    }

    document.querySelectorAll("[data-project]").forEach(button => {

        button.addEventListener("click", () => {

            const project = caseStudies[button.dataset.project];

            if (!project) return;

            casebody.innerHTML = `

                <span class="eyebrow">
                    ${project.category}
                </span>

                <h2>${project.title}</h2>

                <div class="tags">
                    ${project.tools.map(tool =>
                        `<span>${tool}</span>`
                    ).join("")}
                </div>

                <h3>Project Overview</h3>

                <p>${project.overview}</p>

                <h3>Business Objectives</h3>

                ${createList(project.objectives)}

                <h3>Analytical Approach</h3>

                ${createList(project.approach)}

                <h3>Key Indicators</h3>

                ${createList(project.indicators)}

                <div class="case-note">

                    Original dashboard, detailed methodology
                    and verified analytical findings will be
                    added to the project documentation.

                </div>

            `;

            dialog.showModal();

        });

    });

    dialog.setAttribute(
        "aria-label",
        "Project case study"
    );

    closeButton.addEventListener("click", () => {

        dialog.close();

    });

    dialog.addEventListener("click", event => {

        if (event.target === dialog) {

            const rect = dialog.getBoundingClientRect();

            const outside =
                event.clientX < rect.left ||
                event.clientX > rect.right ||
                event.clientY < rect.top ||
                event.clientY > rect.bottom;

            if (outside) dialog.close();

        }

    });


    // 6. ACTIVE NAVIGATION

    const sections = document.querySelectorAll(
        "main section[id]"
    );

    const navigationLinks = document.querySelectorAll(
        "#navlinks a"
    );

    function updateNavigation() {

        let activeSection = "home";

        const offset =
            document.querySelector("header").offsetHeight + 40;

        sections.forEach(section => {

            if (section.getBoundingClientRect().top <= offset) {

                activeSection = section.id;

            }

        });

        if (
            window.scrollY + window.innerHeight >=
            document.documentElement.scrollHeight - 10
        ) {
            activeSection = "contact";
        }

        navigationLinks.forEach(link => {

            const active =
                link.getAttribute("href") === "#" + activeSection;

            link.classList.toggle("active", active);

            if (active) {

                link.setAttribute("aria-current", "location");

            } else {

                link.removeAttribute("aria-current");

            }

        });

    }

    window.addEventListener(
        "scroll",
        updateNavigation,
        { passive: true }
    );

    updateNavigation();


    // 7. SUBTLE ENTRANCE ANIMATIONS

    const reducedMotion = window.matchMedia(
        "(prefers-reduced-motion: reduce)"
    ).matches;

    if ("IntersectionObserver" in window && !reducedMotion) {

        const observer = new IntersectionObserver(entries => {

            entries.forEach(entry => {

                if (entry.isIntersecting) {

                    entry.target.animate(

                        [
                            {
                                opacity: 0,
                                translate: "0 12px"
                            },
                            {
                                opacity: 1,
                                translate: "0 0"
                            }
                        ],

                        {
                            duration: 400,
                            easing: "ease-out"
                        }

                    );

                    observer.unobserve(entry.target);

                }

            });

        }, { threshold: 0.1 });

        document.querySelectorAll(
            ".panel, .project, .stats > div"
        ).forEach(element => observer.observe(element));

    }


    // 8. DYNAMIC FOOTER

    document.querySelector("#year").textContent =
        new Date().getFullYear();

});
