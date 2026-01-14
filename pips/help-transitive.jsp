<%-- 
    Document   : help-transitive
    Created on : 09-Sep-2008, 14:37:09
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
    log.println(date + "\t" + ipAddressString + "\thelp-transitive.jsp");
    log.close();
%>

<div class="mainPage">
    <TABLE BORDER="0">
        <TR>
            <TD><img src="images/transitive-diagram.png" title="Network Analysis (Transitive)"></TD>
            <TD VALIGN="middle"><b>Network Analysis (Transitive)</b></TD>
        </TR>
    </TABLE>
    
    <P>
        The transitive score uses the predictions that have been made by all the other features 
        (<A HREF="help-expression.jsp" TITLE="Link to description of gene co-expression">gene co-expression</A>,
        <A HREF="help-orthology.jsp" TITLE="Link to description of orthology">orthology</A>, 
        <A HREF="help-domain.jsp" TITLE="Link to description of domain co-occurrence">domain co-occurrence</A>, 
        <A HREF="help-localisation.jsp" TITLE="Link to description of co-localisation">co-localisation</A> and 
        <A HREF="help-ptm.jsp" TITLE="Link to description of post-translational modifications">post-translational modifications</A>) 
        to make a prediction based on the local topology of the network of interactions between two proteins.
    </P>
    
    <P>
        The predictions are based on the premise that two proteins are more likely to interact if they have a similar 
        set of interactors than if the predicted interactors for the two proteins are completely different.
    </P>
    
    <CENTER>
        <TD><img src="images/transitive-diagram-lrg.png" title="Network Analysis (Transitive)"></TD>
    </CENTER>
</div>
<jsp:include page="googleAnalytics.txt" />
</body>
</html>
