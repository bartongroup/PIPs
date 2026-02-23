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
    Document   : help-ipi
    Created on : 02-Sep-2008, 13:46:01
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
    log.println(date + "\t" + ipAddressString + "\thelp-ipi.jsp");
    log.close();
%>

<div class="mainPage">
    <b>International Protein Index (IPI) - legacy / deprecated</b>,
    <a href="http://www.ebi.ac.uk/IPI/IPIhelp.html" title="Link to IPI">Link</a>
    <p>
        IPI identifiers are supported only for backward compatibility.
        Please use <a href="help-uniprot.jsp" title="UniProt help">UniProt</a> identifiers for new queries.
    </p>
    <p>
        This is a non-redundant reference database maintained by the EBI.   
        The IPI identifier is characterised by:
        <ul>
            <li>IPI[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]</li>
        </ul>
        Some examples include:
        <ul>
            <li><A HREF="html_form_action.jsp?Prot=IPI00016572&Modules_check=on&LR=1">IPI00016572</A></li>
            <li><A HREF="html_form_action.jsp?Prot=IPI00017381&Modules_check=on&LR=1">IPI00017381</A></li>
            <li><A HREF="html_form_action.jsp?Prot=IPI00025087&Modules_check=on&LR=1">IPI00025087</A></li>
            <li><A HREF="html_form_action.jsp?Prot=IPI00003479&Modules_check=on&LR=1">IPI00003479</A></li>
            <li><A HREF="html_form_action.jsp?Prot=IPI00017476&Modules_check=on&LR=1">IPI00017476</A></li>
            <li><A HREF="html_form_action.jsp?Prot=IPI00219841&Modules_check=on&LR=1">IPI00219841</A></li>
        </ul>
    </p>
</div>
<jsp:include page="googleAnalytics.txt" />
</body>
</html>
