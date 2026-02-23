<%-- 
    Document   : help-download
    Created on : 12-Sep-2008, 16:31:12
    Author     : mmcdowall
--%>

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
    log.println(date + "\t" + ipAddressString + "\thelp-download.jsp");
    log.close();
%>

<div class="mainPage">
    <b>Downloads</b>
    
    <P>
        Downloads of the database comparison and predicted interactions &ge; defined Score 
        cut off points are available for download.
    </P>
    <P>
        Accession columns use <a href="help-uniprot.jsp" title="P35249">UniProt</a> identifiers where available.
        If no UniProt mapping exists, a legacy <a href="help-ipi.jsp" title="IPI00018731">IPI</a> identifier is shown.
    </P>
    <P>
        The files are tab separated files.   There are five coloumns:
        <OL>
            <LI>Protein 1 - Name</LI>
            <LI>Protein 1 - Accession (UniProt preferred, legacy IPI fallback)</LI>
            <LI>Protein 2 - Name</LI>
            <LI>Protein 2 - Accession (UniProt preferred, legacy IPI fallback)</LI>
            <LI><A HREF="help-score.jsp">Score</A></LI>
        </OL>
        The character "\t" is used to separate each column.
    </P>
</div>

<jsp:include page="googleAnalytics.txt" />

</body>
</html>
