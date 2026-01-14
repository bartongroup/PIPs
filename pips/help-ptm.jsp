<%-- 
    Document   : help-ptm
    Created on : 09-Sep-2008, 14:29:06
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
    log.println(date + "\t" + ipAddressString + "\thelp-ptm.jsp");
    log.close();
%>

<div class="mainPage">
    <TABLE BORDER="0">
        <TR>
            <TD><img src="images/ptm-diagram.png" title="Post-translational Modification"></TD>
            <TD VALIGN="middle"><b>Co-occurrence of Post-translational Modification, PTM</b></TD>
        </TR>
    </TABLE>
    
    <P>
        The likelihood of interaction is based on the co-occurrence of post-translational modifications (PTMs).
        The annotations of PTMs for humans were obtained from the 
        <a href="http://www.ebi.uniprot.org/index.shtml" title="Link to UniProt">UniProt</a> and 
        <a href="http://www.hprd.org/" title="Link to HPRD">HPRD</a> databases.
    </P>
</div>
<jsp:include page="googleAnalytics.txt" />
</body>
</html>
