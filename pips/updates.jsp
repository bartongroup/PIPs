<%@ page contentType="text/html"%>
<%@ page pageEncoding="UTF-8"%>
<%@ page language="java"%>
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
    <h2 class="mb-3">PIPs Update History</h2>
    <p class="text-muted">Release notes and major changes across versions.</p>

    <div class="table-responsive">
        <table class="table table-sm table-bordered table-striped pips-data-table">
            <thead>
                <tr>
                    <th style="width: 140px;">Date</th>
                    <th>Description of updates</th>
                </tr>
            </thead>
            <tbody>
                <tr>
                    <td>12/09/2008</td>
                    <td>
                        Release of v1.1 of the PIPs database webserver. New features and improvements:
                        <ul class="mb-0 mt-2">
                            <li>Text query search to search protein descriptions and exclude terms from results.</li>
                            <li>Improved Statistics page so interactions can be browsed and downloaded.</li>
                            <li>Improved presentation for Summary of Interactions and Summary of Evidence pages.</li>
                            <li>Web-safe style updates across multiple browsers.</li>
                            <li>New help pages for better user guidance.</li>
                        </ul>
                    </td>
                </tr>
                <tr>
                    <td>15/08/2008</td>
                    <td>
                        Release of v1.0 of the PIPs database webserver. Features include:
                        <ul class="mb-0 mt-2">
                            <li>Search using IPI, RefSeq, or UniProt identifiers.</li>
                            <li>Search using protein sequence or batch searching of IPI identifiers.</li>
                            <li>Summary of interactions and scores for a queried protein.</li>
                            <li>Summary of evidence used to predict interaction between a protein pair.</li>
                            <li>Summary of a protein including interaction counts, sequence, and external links.</li>
                            <li>Java applet to view local network topology around a query protein.</li>
                        </ul>
                    </td>
                </tr>
                <tr>
                    <td>05/07/2007</td>
                    <td>
                        Release of v0.1 of the PIPs database webserver. Features include:
                        <ul class="mb-0 mt-2">
                            <li>Search using IPI, RefSeq, or UniProt identifiers.</li>
                            <li>Summary of interactions and scores for a queried protein.</li>
                        </ul>
                    </td>
                </tr>
            </tbody>
        </table>
    </div>
</div>

<jsp:include page="googleAnalytics.txt" />
</body>
</html>
