<%-- 
    Document   : help-extDatabase
    Created on : 24-Sep-2008, 17:58:01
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
    log.println(date + "\t" + ipAddressString + "\thelp-extDatabase.jsp");
    log.close();
%>

<div class="mainPage">
    <b>External Databases</b>
    
    <P>
        Icon provides an indication if the predicted protein-protein interaction is also observed
        in another database.   Databases include:
        <UL>
            <li><img src="images/bind_logo.png" border="0"> - <a href="http://www.bind.ca/" title="Link to BIND">BIND</a>
            <li><img src="images/dip_logo.png" border="0"> - <a href="http://dip.doe-mbi.ucla.edu/" title="Link to DIP">DIP</a>
            <li><img src="images/HPRDlogo.png" border="0"> - <a href="http://www.hprd.org/" title="Link to HPRD">HPRD</a>
            <li><B> O </B> - <A href="http://ophid.utoronto.ca/ophidv2.201/index.jsp" title="Link to OPHID">OPHID</A>
        </UL>
    </P>
</div>
<jsp:include page="googleAnalytics.txt" />
</body>
</html>
