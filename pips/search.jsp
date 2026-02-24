<%@ page contentType="text/html"%>
<%@ page pageEncoding="UTF-8"%>
<%@ page language="java"%>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.*" %>
<%@ page import="java.text.Collator.*" %>
<%@ page import="java.security.*" %>
<%@ page import="java.util.*" %>
<%@ page import="java.io.*" %>
<%@ page import="org.apache.tomcat.*" %>

<jsp:include page="header.txt" />
<jsp:useBean id="protS" scope="session" class="PIPs.ProtSeqbean" />
<jsp:setProperty name="protS" property="*" />
<jsp:useBean id="pip" scope="session" class="PIPs.PIPbean" />

<%!
    private String esc(String input) {
        if (input == null) {
            return "";
        }
        return input.replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;");
    }
%>

<%
    String t = request.getParameter("t");
    String s = request.getParameter("s");
    String m = request.getParameter("m");

    SimpleDateFormat formatter = new SimpleDateFormat("dd/MM/yyyy H:mm:ss.SSS");
    String date = formatter.format(System.currentTimeMillis());
    String ipAddressString = "";
    if (request.getHeader("x-forwarded-for") == null) {
        ipAddressString = request.getRemoteAddr();
    } else {
        ipAddressString = request.getHeader("x-forwarded-for");
    }
    PrintWriter log = new PrintWriter(new BufferedWriter(new FileWriter(
                    "/usr/local/tomcat/logs/www-pips-AccessLog.txt", true)));
    log.println(date + "\t" + ipAddressString + "\tsearch.jsp");
    log.close();

    String titleClass = (t != null) ? " is-invalid" : "";
    String sequenceClass = (t != null) ? " is-invalid" : "";
    String multiClass = (m != null) ? " is-invalid" : "";
%>

<div class="container py-4">
    <div class="row">
        <div class="col-lg-8">
            <div class="card shadow-sm mb-4 border-0 bg-light">
                <div class="card-body">
                    <h4 class="card-title">Protein Sequence Search</h4>
                    <p class="text-muted">
                        If you have a protein sequence and would like to know if it is in the database,
                        insert only the protein sequence and click Search.
                    </p>
                    <form method="POST" action="action_Search.jsp">
                        <div class="form-group">
                            <label for="title">Protein name</label>
                            <input id="title" class="form-control<%= titleClass %>" type="text" name="title" value="<%= esc(t) %>">
                            <% if (t != null) { %>
                                <div class="invalid-feedback d-block">Please enter a protein name.</div>
                            <% } %>
                        </div>
                        <div class="form-group">
                            <label for="protseq">Protein sequence</label>
                            <textarea id="protseq" class="form-control font-monospace<%= sequenceClass %>" name="protseq" rows="6"><%= esc(s) %></textarea>
                            <% if (t != null) { %>
                                <div class="invalid-feedback d-block">Please enter a protein sequence.</div>
                            <% } %>
                        </div>
                        <input type="hidden" name="searchtype" value="MD5">
                        <button class="btn btn-primary" type="submit">Search</button>
                    </form>
                </div>
            </div>
            <div class="card shadow-sm mb-4 border-0 bg-light">
                <div class="card-body">
                    <h5 class="card-title">Retrieve Existing BLAST Job</h5>
                    <p class="text-muted">If you already have a query reference number, enter it below.</p>
                    <form method="GET" action="blast_retrieve.jsp">
                        <div class="form-row">
                            <div class="col-sm-8 col-md-6 mb-2">
                                <input class="form-control" type="text" name="tag" placeholder="Query reference number">
                            </div>
                            <div class="col-sm-auto mb-2">
                                <button class="btn btn-outline-primary" type="submit">Retrieve</button>
                            </div>
                        </div>
                    </form>
                </div>
            </div>
            <div class="card shadow-sm mb-4 border-0 bg-light">
                <div class="card-body">
                    <h4 class="card-title">Multiple Identifier Search</h4>
                    <p class="text-muted">
                        Enter protein <a href="help-ipi.jsp" title="IPI00018731">IPI</a> identifiers (for example IPI00017381),
                        separated by spaces.
                    </p>
                    <form method="POST" action="multiname_retrieve.jsp">
                        <div class="form-group">
                            <textarea class="form-control<%= multiClass %>" name="names" rows="5"><%= esc(m) %></textarea>
                            <% if (m != null) { %>
                                <div class="invalid-feedback d-block">Please check your identifiers and try again.</div>
                            <% } %>
                        </div>
                        <button class="btn btn-primary" type="submit">Search</button>
                    </form>
                </div>
            </div>
        </div>
        <div class="col-lg-4">
            <div class="card border-info shadow-sm mb-4">
                <div class="card-body">
                    <h6 class="card-title text-info">Search Tips</h6>
                    <ul class="mb-0 pl-3">
                        <li>Use one sequence at a time for MD5 matching.</li>
                        <li>Paste raw FASTA sequence text only.</li>
                        <li>Use Multi Identifier Search for batch IPI lookups.</li>
                    </ul>
                </div>
            </div>
        </div>
    </div>
</div>

<jsp:include page="googleAnalytics.txt" />
</body>
</html>
