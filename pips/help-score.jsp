<%-- 
    Document   : help-score
    Created on : 11-Sep-2008, 17:09:33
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
    log.println(date + "\t" + ipAddressString + "\thelp-score.jsp");
    log.close();
%>

<div class="mainPage">
    <b>Score</b>
    
    <P>
        The total interaction score corresponds to the posterior odds ratio of interaction calculated using 
        a naïve Bayes network as described in 
        <A HREF="http://www.biomedcentral.com/1471-2105/8/239/abstract" TITLE="Link to abstract at the BMC">Scott and Barton 2007</A>.  
    </P>
    
    <P>
        Four different features are considered in the prediction and can each output their own interaction score:
        <UL>
            <LI><A HREF="help-expression.jsp" TITLE="Description of gene co-expression data.">Expression data</A>,</LI>
            <LI><A HREF="help-orthology.jsp" TITLE="Description of orthology data.">Orthology interaction relationships</A>,</LI>
            <LI>
                Protein features (
                <A HREF="help-domain.jsp" TITLE="Description of domain co-occurrence data.">protein domains</A>, 
                <A HREF="help-ptm.jsp" TITLE="Description of post-translational data.">post translational modifications</A> and 
                <A HREF="help-localisation.jsp" TITLE="Description of co-locaisation data.">localisation</A>
                ),
            </LI>
            <LI><A HREF="help-transitive.jsp" TITLE="Description of the Transitive data.">Network topology</A>.</LI>
        </UL>
        The scores calculated by each of these features are combined to output the final interaction score.
    </P>
    
    <P>
        Intuitively, the total score measures how much more likely two proteins are to interact than not to 
        interact, given the evidence considered.
    </P>
    
    <P>
        A total interaction score of 2 means that the probability of interaction is twice as high as the 
        probability of not interacting.
    </P>
</div>
<jsp:include page="googleAnalytics.txt" />
</body>
</html>
