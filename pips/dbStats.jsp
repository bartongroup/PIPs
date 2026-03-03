<%@ page contentType="text/html"%>
<%@ page pageEncoding="UTF-8"%>
<%@ page language="java" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.Collator.*" %>
<%@ page import="java.security.*" %>
<%@ page import="java.util.*" %>
<%@ page import="java.io.*" %>
<%@ page import="org.apache.tomcat.*" %>

<jsp:include page="headerHelpDoc.txt" />
<jsp:useBean id="protS" scope="session" class="PIPs.ProtSeqbean" />
<jsp:setProperty name="protS" property="*" />
<jsp:useBean id="pip" scope="session" class="PIPs.PIPbean" />

<div class="mainPage">
    <h2 class="mb-3">PIPs Database Statistics and Downloads</h2>
    <p class="text-muted">Browse interaction datasets and compare overlap with external resources.</p>

    <h4 class="mt-4">Predicted Interactions</h4>
    <p>
        Number of interactions with <a href="help-score.jsp" title="Description of Score.">score</a> above selected cut-off points.
    </p>
    <p>
        Download files use UniProt accessions where available, with legacy IPI accessions retained as fallback.
    </p>
    <div class="table-responsive">
        <table class="table table-sm table-bordered table-striped pips-data-table">
            <thead>
                <tr>
                    <th>Score cut off</th>
                    <th>Interactions with score &ge; cut off</th>
                    <th style="width: 110px;">Browse</th>
                    <th style="width: 150px;">Download</th>
                </tr>
            </thead>
            <tbody>
                <tr><td>0.25</td><td>79441</td><td><a href="predictedInteractions.jsp?lr=0.25&page=1&division=25">Browse</a></td><td><a href="downloads/PredictedInteractions100.txt">Download</a> (<a href="help-download.jsp">?</a>)</td></tr>
                <tr><td>1.0</td><td>37606</td><td><a href="predictedInteractions.jsp?lr=1&page=1&division=25">Browse</a></td><td><a href="downloads/PredictedInteractions400.txt">Download</a> (<a href="help-download.jsp">?</a>)</td></tr>
                <tr><td>2.5</td><td>25598</td><td><a href="predictedInteractions.jsp?lr=2.5&page=1&division=25">Browse</a></td><td><a href="downloads/PredictedInteractions1000.txt">Download</a> (<a href="help-download.jsp">?</a>)</td></tr>
                <tr><td>25</td><td>5394</td><td><a href="predictedInteractions.jsp?lr=25&page=1&division=25">Browse</a></td><td><a href="downloads/PredictedInteractions10000.txt">Download</a> (<a href="help-download.jsp">?</a>)</td></tr>
                <tr><td>250</td><td>1232</td><td><a href="predictedInteractions.jsp?lr=250&page=1&division=25">Browse</a></td><td><a href="downloads/PredictedInteractions100000.txt">Download</a> (<a href="help-download.jsp">?</a>)</td></tr>
                <tr><td>2500</td><td>498</td><td><a href="predictedInteractions.jsp?lr=2500&page=1&division=25">Browse</a></td><td><a href="downloads/PredictedInteractions1000000.txt">Download</a> (<a href="help-download.jsp">?</a>)</td></tr>
            </tbody>
        </table>
    </div>

    <h4 class="mt-4">Overlap With Other Databases</h4>
    <p>
        Calculations are based on fixed datasets from the time predictions were generated, with source download dates listed.
    </p>
    <div class="table-responsive">
        <table class="table table-sm table-bordered table-striped pips-data-table">
            <thead>
                <tr>
                    <th>Database</th>
                    <th>Date</th>
                    <th>Common interactions</th>
                    <th style="width: 110px;">Browse</th>
                    <th style="width: 150px;">Download</th>
                </tr>
            </thead>
            <tbody>
                <tr><td><a href="http://www.hprd.org" title="Link to HPRD">HPRD</a> (06/2006)</td><td>12/07/2006</td><td>2814</td><td><a href="commonInteractions.jsp?db=hprd&page=1&division=25">Browse</a></td><td><a href="downloads/CommonInteractionsHPRD.txt">Download</a> (<a href="help-download.jsp">?</a>)</td></tr>
                <tr><td><a href="http://dip.doe-mbi.ucla.edu/dip" title="Link to DIP">DIP</a></td><td>06/04/2006</td><td>110</td><td><a href="commonInteractions.jsp?db=dip&page=1&division=25">Browse</a></td><td><a href="downloads/CommonInteractionsDIP.txt">Download</a> (<a href="help-download.jsp">?</a>)</td></tr>
                <tr><td><a href="http://bond.unleashedinformatics.com" title="Link to BIND">BIND</a> (v3.2)</td><td>12/04/2006</td><td>370</td><td><a href="commonInteractions.jsp?db=bind&page=1&division=25">Browse</a></td><td><a href="downloads/CommonInteractionsBIND.txt">Download</a> (<a href="help-download.jsp">?</a>)</td></tr>
                <tr><td><a href="http://ophid.utoronto.ca/ophid" title="Link to OPHID">OPHID</a></td><td>06/04/2006</td><td>1379</td><td><a href="commonInteractions.jsp?db=ophid&page=1&division=25">Browse</a></td><td><a href="downloads/CommonInteractionsOPHID.txt">Download</a> (<a href="help-download.jsp">?</a>)</td></tr>
                <tr><td colspan="2">Total common</td><td>3391</td><td><a href="commonInteractions.jsp?db=all&page=1&division=25">Browse</a></td><td><a href="downloads/CommonInteractionsALL.txt">Download</a> (<a href="help-download.jsp">?</a>)</td></tr>
                <tr><td colspan="2">Total unique to PIPs</td><td>34215</td><td></td><td><a href="downloads/UniqueInteractionsPIPs.txt">Download</a> (<a href="help-download.jsp">?</a>)</td></tr>
            </tbody>
        </table>
    </div>
</div>

<jsp:include page="googleAnalytics.txt" />
</body>
</html>
