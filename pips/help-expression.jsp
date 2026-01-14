<%-- 
    Document   : help-expression
    Created on : 09-Sep-2008, 13:13:43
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
    log.println(date + "\t" + ipAddressString + "\thelp-expression.jsp");
    log.close();
%>

<div class="mainPage">
    <TABLE BORDER="0">
        <TR>
            <TD><img src="images/expression-diagram.png" title="Gene Co-expression"></TD>
            <TD VALIGN="middle"><b>Gene Co-expression</b></TD>
        </TR>
    </TABLE>
    
    <p>
        The data used is derived from the 
        <A href="http://www.ncbi.nlm.nih.gov/sites/entrez?db=gds&cmd=search&term=GDS596" title="Link to NCBI GEO website">GDS596</A>
        dataset.   This contains the profiles for 79 physiologically normal tissues collated from several sources.
    </p>
    
    <P>
        The likelihood of interaction is calculated based on the hypothesis that proteins that are co-expressed
        are more likely to interact than two proteins selected at random.
    </P>
    
    <P>
        The correlation is represented as a Pearson's Correlation.
    </P>
</div>
<jsp:include page="googleAnalytics.txt" />
</body>
</html>
