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
    Document   : help-uniprot
    Created on : 02-Sep-2008, 15:33:01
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
    <b>UniProt</b>,  
    <a href="http://www.ebi.uniprot.org/index.shtml" title="Link to UniProt">Link</a>
    <p>
        UniProt is the default identifier used throughout this website.
    </p>
    <p>
        The UniProt identifier is characterised by:
        <ul>
            <li>[A-N,R-Z][0-9][A-Z][A-Z,0-9][A-Z,0-9][0-9]</li>
            <li>[O,P,Q][0-9][A-Z,0-9][A-Z,0-9][A-Z,0-9][0-9]</li>
        </ul>
        Some examples include:
        <ul>
            <li><A HREF="html_form_action.jsp?Prot=P62308&Modules_check=on&LR=1">P62308</A></li>
            <li><A HREF="html_form_action.jsp?Prot=P35249&Modules_check=on&LR=1">P35249</A></li>
            <li><A HREF="html_form_action.jsp?Prot=P04637-1&Modules_check=on&LR=1">P04637-1</A></li>
            <li><A HREF="html_form_action.jsp?Prot=P28482&Modules_check=on&LR=1">P28482</A></li>
            <li><A HREF="html_form_action.jsp?Prot=P19235&Modules_check=on&LR=1">P19235</A></li>
            <li><A HREF="html_form_action.jsp?Prot=P18858&Modules_check=on&LR=1">P18858</A></li>
        </ul>
    </p>
</div>
<jsp:include page="googleAnalytics.txt" />
</body>
</html>
