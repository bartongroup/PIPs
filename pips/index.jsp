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
<div class="container py-4">
    <div class="row">
        <div class="col-lg-4 mb-4">
            <div class="card h-100 shadow-sm border-0 bg-light">
                <div class="card-body">
                    <h5 class="card-title mb-1">Quick Search</h5>
                    <p class="small text-muted mb-3">Jump to interaction results by identifier. <a href="search.jsp">Advanced Search</a></p>
                    <form name="tagInput" action="html_form_action.jsp" method="get">
                        <div class="form-group">
                            <label for="Prot">Protein identifier</label>
                            <input id="Prot" class="form-control" type="text" name="Prot" maxlength="12" placeholder="eg IPI00017381">
                            <small class="form-text text-muted">
                                Supported:
                                <a href="help-ipi.jsp" title="IPI00018731">IPI</a>,
                                <a href="help-refseq.jsp" title="NP_002907">RefSeq</a>,
                                <a href="help-uniprot.jsp" title="P35249">UniProt</a>.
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
                        <div class="d-flex">
                            <button class="btn btn-primary mr-2" type="submit">Submit</button>
                            <button class="btn btn-outline-secondary" type="reset">Reset</button>
                        </div>
                    </form>
                    <hr>
                    <h6 class="mb-1">Text Search</h6>
                    <p class="small text-muted mb-3"><a href="help-textSearch.jsp">How to use Text Search</a></p>
                    <form name="textInput" action="textSearch.jsp" method="get">
                        <input type="hidden" name="page" value="1">
                        <input type="hidden" name="division" value="25">
                        <div class="form-group">
                            <label for="searchTerm">Search term</label>
                            <input id="searchTerm" class="form-control" type="text" name="searchTerm" maxlength="100">
                            <small class="form-text text-muted">Separate multiple terms with spaces, for example: replication factor.</small>
                        </div>
                        <div class="d-flex">
                            <button class="btn btn-primary mr-2" type="submit">Submit</button>
                            <button class="btn btn-outline-secondary" type="reset">Reset</button>
                        </div>
                    </form>
                </div>
            </div>
        </div>
        <div class="col-lg-8 mb-4">
            <div class="card shadow-sm h-100 border-0 bg-light">
                <div class="card-body">
                    <div class="d-flex justify-content-between align-items-start mb-3">
                        <h5 class="card-title mb-0">What Does PIPs Do?</h5>
                        <a href="HelpDoc.jsp" title="Link to Help Documentation">Help Document</a>
                    </div>
                    <p>
                        PIPs is a database of predicted human protein-protein interactions. The predictions are generated
                        using a naïve Bayesian classifier to calculate a <a href="help-score.jsp" title="Description of Score.">score</a>
                        for each interaction. There are 37606 interactions with score &ge; 1, indicating the interaction
                        is more likely to occur than not.
                    </p>
                    <p>The probability of interaction between two proteins is calculated by combining these features:</p>
                    <div class="row text-center">
                        <div class="col-md-4 mb-3">
                            <a href="help-expression.jsp" title="Description of gene co-expression data.">Gene Co-expression</a>
                            <div class="mt-2">
                                <a href="help-expression.jsp"><img src="images/expression-diagram.png" alt="Gene Co-expression"></a>
                            </div>
                        </div>
                        <div class="col-md-4 mb-3">
                            <a href="help-orthology.jsp" title="Description of orthology data.">Orthology</a>
                            <div class="mt-2">
                                <a href="help-orthology.jsp"><img src="images/orthology-diagram.png" alt="Orthology"></a>
                            </div>
                        </div>
                        <div class="col-md-4 mb-3">
                            <a href="help-domain.jsp" title="Description of domain co-occurrence data.">Domain Co-occurrence</a>
                            <div class="mt-2">
                                <a href="help-domain.jsp"><img src="images/domain-diagram.png" alt="Domain Co-occurrence"></a>
                            </div>
                        </div>
                        <div class="col-md-4 mb-3">
                            <a href="help-localisation.jsp" title="Description of co-locaisation data.">Co-localisation</a>
                            <div class="mt-2">
                                <a href="help-localisation.jsp"><img src="images/localisation-diagram.png" alt="Co-localisation"></a>
                            </div>
                        </div>
                        <div class="col-md-4 mb-3">
                            <a href="help-ptm.jsp" title="Description of post-translational data.">Post Translational Modification</a>
                            <div class="mt-2">
                                <a href="help-ptm.jsp"><img src="images/ptm-diagram.png" alt="Post Translational Modification"></a>
                            </div>
                        </div>
                        <div class="col-md-4 mb-3">
                            <a href="help-transitive.jsp" title="Description of the Transitive data.">Network Analysis (Transitive)</a>
                            <div class="mt-2">
                                <a href="help-transitive.jsp"><img src="images/transitive-diagram.png" alt="Network Analysis"></a>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
    <div class="row">
        <div class="col-12">
            <div class="card shadow-sm mb-4 border-0 bg-light">
                <div class="card-body">
                    <h5 class="card-title">If you use this server in your work, please cite:</h5>
                    <p>
                        McDowall, MD, Scott, MS and Barton, GJ <b>PIPs: Human protein-protein interactions prediction database</b>
                        <i>Nucleic Acids Research</i> <b>37</b>:D651-D656 <b>2009</b>,
                        <a href="http://nar.oxfordjournals.org/cgi/content/abstract/gkn870" title="Link to abstract at NAR">Abstract</a>,
                        doi: <a href="http://dx.doi.org/10.1093/nar/gkn870" title="DOI: Link to Abstract">10.1093/nar/gkn870</a>.
                    </p>
                    <p class="mb-0">
                        Scott, MS and Barton, GJ <b>Probabilistic prediction and ranking of human protein-protein interactions</b>
                        <i>BMC Bioinformatics</i> <b>2007 8</b>:239-260
                        <a href="http://www.biomedcentral.com/1471-2105/8/239/abstract" title="Link to abstract at BMC Bioinformatics">Abstract</a>
                    </p>
                </div>
            </div>
        </div>
    </div>
</div>

<jsp:include page="googleAnalytics.txt" />

</body>
</html>
