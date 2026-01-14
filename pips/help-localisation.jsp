<%-- 
    Document   : help-localisation
    Created on : 09-Sep-2008, 14:09:47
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
    log.println(date + "\t" + ipAddressString + "\thelp-localisation.jsp");
    log.close();
%>

<div class="mainPage">
    <TABLE BORDER="0">
        <TR>
            <TD><img src="images/localisation-diagram.png" title="Co-localisation"></TD>
            <TD VALIGN="middle"><b>Co-localisation</b></TD>
        </TR>
    </TABLE>
    
    <P>
        Interacting proteins are more likely to be annotated as being present within the same cellular compartment.   A full set 
        of localisation data was generated using the 
        <A HREF="http://www.ncbi.nlm.nih.gov/pubmed/15466294">Protein Subcellular Localization Tool (PSLT)</A>.
        The PSLT was used to classify protein pairs into 4 groups:
        <UL>
            <LI>Protein pairs in the same compartment,</LI>
            <LI>Protein pairs in neighbouring compartments,</LI>
            <LI>Protein pairs in non-neighbouring compartments,</LI>
            <LI>Proteins with no localisation predictions.</LI>
        </UL>
    </P>
</div>
<jsp:include page="googleAnalytics.txt" />
</body>
</html>
