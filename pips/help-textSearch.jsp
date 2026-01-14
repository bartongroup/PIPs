<%-- 
    Document   : help-textSearch
    Created on : 10-Sep-2008, 15:21:42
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
    log.println(date + "\t" + ipAddressString + "\thelp-textSearch.jsp");
    log.close();
%>

<div class="mainPage">
    <b>Text Searching</b>
    
    <p>
        The text search performs a query across all of the descriptions for proteins that are within the database.
    </p>
    
    <B>Query Syntax</B>
    <P>
        <UL>
            <LI>Each term within the query should be separated by a space.</LI>
            <LI>Each term must have a length &ge; 3</LI>
            <LI>Use the minimum common string that you wish to search for (eg to search for "factor" and 
            "factors", search using the term "factor")</LI>
        </UL>
    </P>
    
    <P>
        It is also possible to indicate terms that you do not want to be included in the search results.   Once
        you have listed the terms that you want to search for use the "NOT" command then type each term that is not 
        to be included in the output.
    </P>
    
    <P>
        For example the text search query:
        <UL>
            <LI>replication factor NOT licensing</LI>
        </UL>
        will bring back a search where the protein description contains the words "replication" or "factor", but not 
        proteins that contain the word "licensing".
    </P>
</div>
<jsp:include page="googleAnalytics.txt" />
</body>
</html>
