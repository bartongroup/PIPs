<%-- 
    Document   : help-orthology
    Created on : 09-Sep-2008, 13:31:23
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
    log.println(date + "\t" + ipAddressString + "\thelp-orthology.jsp");
    log.close();
%>

<div class="mainPage">
    <TABLE BORDER="0">
        <TR>
            <TD><img src="images/orthology-diagram.png" title="Orthology"></TD>
            <TD VALIGN="middle"><b>Orthology</b></TD>
        </TR>
    </TABLE>
    
    <P>
        Interactions that are inferred based on orthologous data rely on the assumption that if the two proteins
        have been observed to interact in a second organism then they are likely to interact.
    </P>
    
    <center>
        <img src="images/orthology-diagram-lrg.png" title="Orthology">
    </center>
    
    <P>
        Orthology maps between human, yeast fly and worm have been downloaded from the 
        <A HREF="http://inparanoid.sbc.su.se/cgi-bin/index.cgi" TITLE="Link to InParanoid">InParanoid</A> 
        database.
    </P>
</div>
<jsp:include page="googleAnalytics.txt" />
</body>
</html>
