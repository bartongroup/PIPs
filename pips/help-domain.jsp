<%-- 
    Document   : help-domain
    Created on : 09-Sep-2008, 13:58:42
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
    log.println(date + "\t" + ipAddressString + "\thelp-domain.jsp");
    log.close();
%>

<div class="mainPage">
    <TABLE BORDER="0">
        <TR>
            <TD><img src="images/domain-diagram.png" title="Domain Co-Occurrence"></TD>
            <TD VALIGN="middle"><b>Domain Co-Occurrence</b></TD>
        </TR>
    </TABLE>
    
    <P>
        Based on the hypothesis that if two domains are found to interact between one pair of proteins, a second pair of
        proteins that have the same domains are also likely to interact.
    </P>
    
    <P>
        Domain and motif information has been collated from the 
        <A HREF="http://www.ebi.ac.uk/interpro/">InterPro</A> database.   The chi-square test was used to measure
        the likelihood of co-occurrence of specific domains.
    </P>
</div>

<jsp:include page="googleAnalytics.txt" />

</body>
</html>
