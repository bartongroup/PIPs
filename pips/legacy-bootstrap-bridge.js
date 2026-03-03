(function () {
    function isPaginationTable(table) {
        var text = (table.textContent || "").toLowerCase();
        var links = table.querySelectorAll("a").length;
        var border = table.getAttribute("border");
        if (links >= 2 && (text.indexOf("start") !== -1 || text.indexOf("next") !== -1 || text.indexOf("previous") !== -1)) {
            return true;
        }
        return border === "0";
    }

    function wrapTable(table) {
        if (table.closest(".table-responsive")) {
            return;
        }
        var wrapper = document.createElement("div");
        wrapper.className = "table-responsive pips-table-wrap";
        table.parentNode.insertBefore(wrapper, table);
        wrapper.appendChild(table);
    }

    function addButtonClass(control, style) {
        if (control.classList.contains("btn")) {
            return;
        }
        control.classList.add("btn", style);
    }

    document.addEventListener("DOMContentLoaded", function () {
        document.querySelectorAll(".mainPage, .protInfo, .interactions").forEach(function (panel) {
            panel.classList.add("pips-panel");
        });

        document.querySelectorAll("table").forEach(function (table) {
            if (table.closest(".navbar")) {
                return;
            }

            if (isPaginationTable(table)) {
                table.classList.add("pips-pagination-table");
                return;
            }

            table.classList.add("table", "table-sm", "table-bordered", "table-hover", "pips-data-table");
            if (table.querySelectorAll("tr").length > 6) {
                table.classList.add("table-striped");
            }
            wrapTable(table);
        });

        document.querySelectorAll("form").forEach(function (form) {
            form.classList.add("pips-legacy-form");
        });

        document.querySelectorAll("input, textarea, select, button").forEach(function (control) {
            var tag = control.tagName.toLowerCase();
            var type = (control.getAttribute("type") || "").toLowerCase();

            if (tag === "input" && (type === "hidden" || type === "image")) {
                return;
            }

            if (tag === "input" && (type === "submit" || type === "button")) {
                addButtonClass(control, "btn-primary");
                return;
            }

            if (tag === "input" && type === "reset") {
                addButtonClass(control, "btn-outline-secondary");
                return;
            }

            if (tag === "button") {
                addButtonClass(control, "btn-primary");
                return;
            }

            if (tag === "input" && (type === "checkbox" || type === "radio")) {
                control.classList.add("form-check-input");
                return;
            }

            if (tag === "select" || tag === "textarea") {
                control.classList.add("form-control");
                return;
            }

            if (tag === "input") {
                control.classList.add("form-control");
            }
        });
    });
})();
