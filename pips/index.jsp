<%@ page contentType="text/html"%>
<%@ page pageEncoding="UTF-8"%>
<%@ page language="java"%>
<%@ page import="java.applet.*" %>
<%@ page import="java.net.*" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.*" %>
<%@ page import="java.text.Collator.*" %>
<%@ page import="java.security.*" %>
<%@ page import="java.util.*" %>
<%@ page import="java.io.*" %>
<%@ page import="javax.servlet.http.*" %>


<jsp:include page="header.txt" />
<jsp:useBean id="protS" scope="session" class="PIPs.ProtSeqbean" />
<jsp:setProperty name="protS" property="*" />
<jsp:useBean id="pip" scope="session" class="PIPs.PIPbean" />

<%
    SimpleDateFormat formatter = new SimpleDateFormat("dd/MM/yyyy H:mm:ss.SSS");
    String date = formatter.format(System.currentTimeMillis());
    //String ipAddressString = System.getenv("HTTP_X_FORWARDED_FOR");
    //String[] ipAddressList = ipAddressString.split(",");
    //String ipAddressString = request.getRemoteAddr();
    String ipAddressString = "";
    if (request.getHeader("x-forwarded-for") == null) {
        ipAddressString = request.getRemoteAddr();
    } else {
        ipAddressString = request.getHeader("x-forwarded-for");
    }
    /*String ipHostString = "";
    if (request.getHeader("x-forwarded-host") == null) {
        ipHostString = request.getRemoteHost();
    } else {
        ipHostString = request.getHeader("x-forwarded-host");
    }*/
    PrintWriter log = new PrintWriter(new BufferedWriter(new FileWriter(
                    "/usr/local/tomcat/logs/www-pips-AccessLog.txt", true)));
    log.println(date + "\t" + ipAddressString + "\tindex.jsp");
    log.close();
%>
<div class="container pips-home-page" id="content">
    <div class="row my-4">
        <div class="col-12">
            <div class="card border-0 bg-light shadow-sm">
                <div class="card-body py-5 text-center text-md-left">
                    <h1 class="h2 font-weight-bold mb-3">PIPs: Predicted Human Protein-Protein Interactions With Explainable Evidence</h1>
                    <p class="lead">
                        PIPs is a web server of predicted protein-protein interactions in human, generated from a naive Bayesian model integrating multiple evidence types.
                    </p>
                    <div class="d-md-flex align-items-start mt-3">
                        <div class="mr-md-4 mb-3 mb-md-0">
                            <p class="text-uppercase text-muted font-weight-bold mb-1 small">Prediction Resource</p>
                            <p class="mb-0">Explore scored interaction predictions for human proteins with direct links to summaries, interaction tables, and evidence pages.</p>
                        </div>
                        <div>
                            <p class="text-uppercase text-muted font-weight-bold mb-1 small">Unique Strength</p>
                            <p class="mb-0">The evidence presentation explains each model prediction with module-level support across expression, orthology, domains, PTM, localisation, and transitive network features.</p>
                        </div>
                    </div>
                    <div class="d-flex flex-column flex-md-row align-items-center mt-4" id="hero-cta-buttons">
                        <a class="btn btn-primary btn-lg mb-3 mb-md-0 mr-md-3" id="hero-lookup-button" href="#cta-panel" data-toggle-tab="cta-lookup" aria-pressed="true">Protein Lookup</a>
                        <a class="btn btn-outline-primary btn-lg mb-3 mb-md-0 mr-md-3" id="hero-text-button" href="#cta-panel" data-toggle-tab="cta-text" aria-pressed="false">Text Query</a>
                        <a class="btn btn-outline-primary btn-lg" id="hero-learn-button" href="#cta-panel" data-toggle-tab="cta-learn" aria-pressed="false">Learn More</a>
                    </div>
                    <p class="text-muted small mt-3 mb-0">PIPs @ University of Dundee | Released 2007 | Barton Group | Part of DRSASP</p>
                </div>
            </div>
        </div>
    </div>

    <div class="my-4" id="cta-panel">
        <div class="cta-panel-wrapper">
            <ul class="nav nav-pills cta-nav" role="tablist" aria-label="PIPs panel navigation">
                <li class="nav-item" role="presentation">
                    <a class="nav-link active" href="#cta-lookup" data-toggle-tab="cta-lookup" role="tab" aria-controls="cta-lookup" aria-selected="true">Protein Lookup</a>
                </li>
                <li class="nav-item" role="presentation">
                    <a class="nav-link" href="#cta-text" data-toggle-tab="cta-text" role="tab" aria-controls="cta-text" aria-selected="false">Text Query</a>
                </li>
                <li class="nav-item" role="presentation">
                    <a class="nav-link" href="#cta-learn" data-toggle-tab="cta-learn" role="tab" aria-controls="cta-learn" aria-selected="false">Learn More</a>
                </li>
            </ul>

            <div class="tab-content" id="cta-tabContent">
                <div class="tab-pane fade show active" id="cta-lookup" role="tabpanel">
                    <div class="row">
                        <div class="col-lg-6 mb-4">
                            <div class="card shadow-sm h-100">
                                <div class="card-header bg-white">
                                    <h2 class="h4 mb-0">Find Interactions by Protein</h2>
                                </div>
                                <div class="card-body">
                                    <form name="tagInput" action="html_form_action.jsp" method="get">
                                        <div class="form-group">
                                            <label for="Prot">Protein identifier</label>
                                            <input id="Prot" class="form-control" type="text" name="Prot" maxlength="20" placeholder="eg P35249">
                                            <small class="form-text text-muted">
                                                Supported:
                                                <a href="help-uniprot.jsp" title="P35249">UniProt</a> (default),
                                                <a href="help-refseq.jsp" title="NP_002907">RefSeq</a>,
                                                legacy <a href="help-ipi.jsp" title="IPI00018731">IPI</a>.
                                            </small>
                                        </div>
                                        <div class="form-group form-check">
                                            <input id="modules" class="form-check-input" type="checkbox" name="Modules_check" checked>
                                            <label class="form-check-label" for="modules">Display module breakdown</label>
                                        </div>
                                        <div class="form-group">
                                            <label for="LR">Minimum score <a href="help-score.jsp" title="Description of Score.">?</a></label>
                                            <input id="LR" class="form-control" type="text" name="LR" value="1.0">
                                        </div>
                                        <button class="btn btn-primary mr-2" type="submit">Run Lookup</button>
                                        <button class="btn btn-outline-secondary" type="reset">Reset</button>
                                    </form>
                                </div>
                            </div>
                        </div>
                        <div class="col-lg-6 mb-4">
                            <div class="card shadow-sm h-100">
                                <div class="card-header bg-white">
                                    <h3 class="h5 mb-0">What You Get</h3>
                                </div>
                                <div class="card-body">
                                    <ul class="mb-0">
                                        <li>Predicted interaction partners at configurable score thresholds</li>
                                        <li>Module-level evidence breakdown per interaction pair</li>
                                        <li>Links to protein summary pages and external resources</li>
                                        <li>Direct navigation to evidence pages explaining model support</li>
                                    </ul>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="tab-pane fade" id="cta-text" role="tabpanel">
                    <div class="row">
                        <div class="col-lg-6 mb-4">
                            <div class="card shadow-sm h-100">
                                <div class="card-header bg-white">
                                    <h2 class="h4 mb-0">Query by Text</h2>
                                </div>
                                <div class="card-body">
                                    <p class="text-muted">Search proteins by annotation terms, including exclusion queries using NOT.</p>
                                    <form name="textInput" action="textSearch.jsp" method="get">
                                        <input type="hidden" name="page" value="1">
                                        <input type="hidden" name="division" value="25">
                                        <div class="form-group">
                                            <label for="searchTerm">Search term</label>
                                            <input id="searchTerm" class="form-control" type="text" name="searchTerm" maxlength="100" placeholder="eg replication factor NOT licensing">
                                            <small class="form-text text-muted">Separate terms with spaces and use NOT to exclude terms.</small>
                                        </div>
                                        <button class="btn btn-primary mr-2" type="submit">Run Text Query</button>
                                        <button class="btn btn-outline-secondary" type="reset">Reset</button>
                                    </form>
                                </div>
                            </div>
                        </div>
                        <div class="col-lg-6 mb-4">
                            <div class="card shadow-sm h-100">
                                <div class="card-header bg-white">
                                    <h3 class="h5 mb-0">Tips</h3>
                                </div>
                                <div class="card-body">
                                    <ul class="mb-0">
                                        <li>Use terms with length of at least 3 characters</li>
                                        <li>Match annotation phrases using minimal root words</li>
                                        <li>Combine terms to narrow results, then add NOT exclusions</li>
                                        <li>Open the Protein Summary page for interaction drill-down</li>
                                    </ul>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="tab-pane fade" id="cta-learn" role="tabpanel">
                    <div class="row">
                        <div class="col-12">
                            <div class="card shadow-sm">
                                <div class="card-header bg-white d-flex justify-content-between align-items-center">
                                    <h2 class="h4 mb-0">What Does PIPs Do?</h2>
                                    <a class="small" href="HelpDoc.jsp" title="Link to Help Documentation">Help Document</a>
                                </div>
                                <div class="card-body">
                                    <p>
                                        PIPs is a database of predicted human protein-protein interactions. The predictions have been made
                                        using a naive Bayesian classifier to calculate a <a href="help-score.jsp" title="Description of Score.">score</a>
                                        of interaction. There are 37606 interactions with a score &ge; 1 indicating that the interaction is
                                        more likely to occur than not to occur.
                                    </p>
                                    <p class="mb-3">The probability of interaction between two proteins is calculated by combining different features including:</p>
                                    <div class="row text-center pips-home-modules">
                                        <div class="col-md-4 mb-3">
                                            <a href="help-expression.jsp" title="Description of gene co-expression data.">Gene Co-expression</a>
                                            <div class="mt-2">
                                                <a href="help-expression.jsp"><img src="images/expression-diagram.png" alt="Gene Co-expression" class="img-fluid"></a>
                                            </div>
                                        </div>
                                        <div class="col-md-4 mb-3">
                                            <a href="help-orthology.jsp" title="Description of orthology data.">Orthology</a>
                                            <div class="mt-2">
                                                <a href="help-orthology.jsp"><img src="images/orthology-diagram.png" alt="Orthology" class="img-fluid"></a>
                                            </div>
                                        </div>
                                        <div class="col-md-4 mb-3">
                                            <a href="help-domain.jsp" title="Description of domain co-occurrence data.">Domain Co-occurrence</a>
                                            <div class="mt-2">
                                                <a href="help-domain.jsp"><img src="images/domain-diagram.png" alt="Domain Co-occurrence" class="img-fluid"></a>
                                            </div>
                                        </div>
                                        <div class="col-md-4 mb-3">
                                            <a href="help-localisation.jsp" title="Description of co-localisation data.">Co-localisation</a>
                                            <div class="mt-2">
                                                <a href="help-localisation.jsp"><img src="images/localisation-diagram.png" alt="Co-localisation" class="img-fluid"></a>
                                            </div>
                                        </div>
                                        <div class="col-md-4 mb-3">
                                            <a href="help-ptm.jsp" title="Description of post-translational data.">Post Translational Modification</a>
                                            <div class="mt-2">
                                                <a href="help-ptm.jsp"><img src="images/ptm-diagram.png" alt="Post Translational Modification" class="img-fluid"></a>
                                            </div>
                                        </div>
                                        <div class="col-md-4 mb-3">
                                            <a href="help-transitive.jsp" title="Description of transitive network data.">Network Analysis (Transitive)</a>
                                            <div class="mt-2">
                                                <a href="help-transitive.jsp"><img src="images/transitive-diagram.png" alt="Network Analysis" class="img-fluid"></a>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <div class="row my-5">
        <div class="col-12 col-lg-7 mb-4 mb-lg-0">
            <div class="card shadow-sm h-100" id="about">
                <div class="card-header bg-white">
                    <h3 class="h5 mb-0">About PIPs <a href="#about">&#182;</a></h3>
                </div>
                <div class="card-body">
                    <p>
                        PIPs was released in 2007 by the <a href="https://www.compbio.dundee.ac.uk/">Barton Group</a> to provide a browsable resource of predicted human protein-protein interactions with transparent model evidence.
                    </p>
                    <p>
                        Original PIPs work was led by Mark D. McDowall and Michelle S. Scott with Geoff Barton. PIPs is part of DRSASP and is developed and maintained by Stuart MacGowan.
                    </p>
                    <div class="border-top pt-3 mt-4" id="funding">
                        <h4 class="h6 text-uppercase text-muted mb-2">Current Funding</h4>
                        <p class="mb-3">
                            Development is supported by the UKRI BBSRC Bioinformatics and Biological Resources Grant "The Dundee Resource for Sequence Analysis and Structure Prediction" (BB/R014752/1) awarded to Prof. Geoff Barton.
                        </p>
                        <a href="https://bbsrc.ukri.org/" target="_blank" rel="noopener">
                            <img src="images/bbsrc-logo.png" style="max-width: 100%;" alt="UKRI BBSRC logo">
                        </a>
                    </div>
                </div>
            </div>
        </div>
        <div class="col-12 col-lg-5">
            <div class="card shadow-sm h-100" id="contact">
                <div class="card-header bg-white">
                    <h3 class="h5 mb-0">Contact & Citation <a href="#contact">&#182;</a></h3>
                </div>
                <div class="card-body">
                    <p class="mb-3">
                        We welcome feedback on PIPs, the evidence summaries, and integration with DRSASP resources.
                    </p>
                    <address class="mb-4">
                        <strong>The Barton Group</strong><br>
                        Division of Computational Biology<br>
                        School of Life Sciences<br>
                        University of Dundee<br>
                        Dow Street<br>
                        Dundee, DD1 5EH<br>
                        Scotland, UK
                    </address>
                    <div class="border-top pt-3" id="references">
                        <h4 class="h6 text-uppercase text-muted mb-2">Recommended Citations</h4>
                        <p class="mb-2">
                            McDowall, MD, Scott, MS and Barton, GJ. <cite>PIPs: Human protein-protein interactions prediction database</cite>.
                            <em>Nucleic Acids Research</em> 37:D651-D656 (2009). <a href="https://doi.org/10.1093/nar/gkn870">https://doi.org/10.1093/nar/gkn870</a>
                        </p>
                        <p class="mb-0">
                            Scott, MS and Barton, GJ. <cite>Probabilistic prediction and ranking of human protein-protein interactions</cite>.
                            <em>BMC Bioinformatics</em> 8:239 (2007). <a href="https://doi.org/10.1186/1471-2105-8-239">https://doi.org/10.1186/1471-2105-8-239</a>
                        </p>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

<script type="text/javascript">
    $(function () {
        var $panes = $("#cta-tabContent .tab-pane");
        var $lookupButton = $("#hero-lookup-button");
        var $textButton = $("#hero-text-button");
        var $learnButton = $("#hero-learn-button");
        var $pills = $(".cta-nav [data-toggle-tab]");
        var hasInitialized = false;

        function scrollToPanel() {
            var $panel = $("#cta-panel");
            if (!$panel.length) return;
            var targetTop = Math.max(0, $panel.offset().top - 8);
            $("html, body").stop(true).animate({ scrollTop: targetTop }, 300);
        }

        function updateButtons(activeTarget) {
            $lookupButton.removeClass("btn-primary").addClass("btn-outline-primary").attr("aria-pressed", "false");
            $textButton.removeClass("btn-primary").addClass("btn-outline-primary").attr("aria-pressed", "false");
            $learnButton.removeClass("btn-primary").addClass("btn-outline-primary").attr("aria-pressed", "false");

            if (activeTarget === "cta-text") {
                $textButton.removeClass("btn-outline-primary").addClass("btn-primary").attr("aria-pressed", "true");
            } else if (activeTarget === "cta-learn") {
                $learnButton.removeClass("btn-outline-primary").addClass("btn-primary").attr("aria-pressed", "true");
            } else {
                $lookupButton.removeClass("btn-outline-primary").addClass("btn-primary").attr("aria-pressed", "true");
            }
        }

        function updatePills(activeTarget) {
            $pills.removeClass("active").attr("aria-selected", "false");
            $pills.filter("[data-toggle-tab='" + activeTarget + "']").addClass("active").attr("aria-selected", "true");
        }

        function setActive(target) {
            var $targetPane = $("#" + target);
            if (!$targetPane.length) {
                target = "cta-lookup";
                $targetPane = $("#cta-lookup");
            }

            var $current = $panes.filter(".show.active");
            if (!hasInitialized) {
                $panes.removeClass("show active").css("opacity", "");
                $targetPane.addClass("show active");
                hasInitialized = true;
                updateButtons(target);
                updatePills(target);
                return;
            }

            if ($current.is($targetPane)) {
                updateButtons(target);
                updatePills(target);
                return;
            }

            var activateTarget = function () {
                $targetPane.stop(true, true).addClass("show active").css("opacity", 0).animate({ opacity: 1 }, 320, function () {
                    $targetPane.css("opacity", "");
                });
            };

            if ($current.length) {
                $current.stop(true, true).animate({ opacity: 0 }, 140, function () {
                    $current.removeClass("show active").css("opacity", "");
                    activateTarget();
                });
            } else {
                activateTarget();
            }

            updateButtons(target);
            updatePills(target);
        }

        $("[data-toggle-tab]").on("click", function (event) {
            var target = $(this).data("toggleTab");
            if (target) {
                event.preventDefault();
                setActive(target);
                if (history && history.replaceState) {
                    history.replaceState(null, "", "#" + target);
                }
                scrollToPanel();
            }
        });

        var initialTarget = window.location.hash ? window.location.hash.substring(1) : "";
        if (initialTarget === "cta-text" || initialTarget === "cta-learn") {
            setActive(initialTarget);
        } else {
            setActive("cta-lookup");
        }

        if (initialTarget === "cta-lookup" || initialTarget === "cta-text" || initialTarget === "cta-learn") {
            setTimeout(scrollToPanel, 0);
        }
    })();
</script>

<jsp:include page="googleAnalytics.txt" />

</body>
</html>
