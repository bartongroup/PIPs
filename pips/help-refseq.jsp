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

<%-- 
    Document   : help-refseq
    Created on : 02-Sep-2008, 15:38:02
    Author     : mmcdowall
--%>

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
    log.println(date + "\t" + ipAddressString + "\thelp-uniprot.jsp");
    log.close();
%>

<div class="mainPage">
    <b>RefSeq</b>,  
    <a href="http://www.ncbi.nlm.nih.gov/RefSeq/" title="Link to RefSeq">Link</a>
    <p>
        The RefSeq identifier that is accepted by this website is:
        <ul>
            <li>NP_[0-9]{6,9}</li>
        </ul>
        Some examples include:
        <ul>
            <li><A HREF="html_form_action.jsp?Prot=NP_003087&Modules_check=on&LR=1">NP_003087</A></li>
            <li><A HREF="html_form_action.jsp?Prot=NP_002907&Modules_check=on&LR=1">NP_002907</A></li>
            <li><A HREF="html_form_action.jsp?Prot=NP_000537&Modules_check=on&LR=1">NP_000537</A></li>
            <li><A HREF="html_form_action.jsp?Prot=NP_002736&Modules_check=on&LR=1">NP_002736</A></li>
            <li><A HREF="html_form_action.jsp?Prot=NP_000112&Modules_check=on&LR=1">NP_000112</A></li>
            <li><A HREF="html_form_action.jsp?Prot=NP_000225&Modules_check=on&LR=1">NP_000225</A></li>
        </ul>
    </p>
</div>
<jsp:include page="googleAnalytics.txt" />
</body>
</html>
