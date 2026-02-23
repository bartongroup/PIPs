<%@ page contentType="text/html"%>
<%@ page pageEncoding="UTF-8"%>
<%@ page language="java"%>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.*" %>
<%@ page import="java.text.Collator.*" %>
<%@ page import="java.security.*" %>
<%@ page import="java.util.*" %>
<%@ page import="java.io.*" %>
<%@ page import="org.apache.tomcat.*" %>

<jsp:include page="header.txt" />
<jsp:useBean id="protS" scope="session" class="PIPs.ProtSeqbean" />
<jsp:setProperty name="protS" property="*" />
<jsp:useBean id="pip" scope="session" class="PIPs.PIPbean" />

<%
    String t = request.getParameter("t");
    String s = request.getParameter("s");
    
    String m = request.getParameter("m");
    
    SimpleDateFormat formatter = new SimpleDateFormat("dd/MM/yyyy H:mm:ss.SSS");
    String date = formatter.format(System.currentTimeMillis());
    String ipAddressString = "";
    if (request.getHeader("x-forwarded-for") == null) {
        ipAddressString = request.getRemoteAddr();
    } else {
        ipAddressString = request.getHeader("x-forwarded-for");
    }
    PrintWriter log = new PrintWriter(new BufferedWriter(new FileWriter(
                    "/usr/local/tomcat/logs/www-pips-AccessLog.txt", true)));
    log.println(date + "\t" + ipAddressString + "\tsearch.jsp");
    log.close();
    
    if (t!=null) {
        out.println("<style type=\"text/css\">");
        out.println("textarea.html-searchtext-box {background-color:ffffff;" +
        "background-repeat:no-repeat;" +
        "background-attachment:fixed;" +
        "border-width:5;" +
        "border-style:solid;" +
        "border-color:FF0000;" +
        "font-family:Arial;" +
        "font-size:12pt;" +
        "color:000000;}");
        out.println("input.html-text-box {background-color:ffffff;" +
        "background-repeat:no-repeat;" +
        "background-attachment:fixed;" +
        "border-width:5;" +
        "border-style:solid;" +
        "border-color:FF0000;" +
        "font-family:Arial;" +
        "font-size:12pt;" +
        "color:000000;}");
        out.println("</style>");
    } else if (m!=null) {
        out.println("<style type=\"text/css\">");
        out.println("textarea.html-multitext-box {background-color:ffffff;" +
        "background-repeat:no-repeat;" +
        "background-attachment:fixed;" +
        "border-width:5;" +
        "border-style:solid;" +
        "border-color:FF0000;" +
        "font-family:Arial;" +
        "font-size:12pt;" +
        "color:000000;}");
        out.println("</style>");
    }
%>

    <div class="mainPage">
        <h3>Protein Sequence Search</h3>
        <p>
            If you have a protein sequence and would like to know if the sequence
            is also within the database, insert ONLY THE PROTEIN SEQUENCE into the text box and 
            press the Search button.
        </p>
        
        <%
        
            if (t!=null) {
                out.println("<form method=\"POST\" action=\"action_Search.jsp\">");
                out.println("PLEASE ENTER A PROTEIN NAME: <input type=\"text\" name=\"title\" size=\"20px\" value=\""+t+"\" class=\"html-text-box\"><br><br>");
                out.println("Protein sequence - PLEASE ENTER A PROTEIN SEQUENCE:<br>");
                out.println("<textarea name=\"protseq\" rows=\"5\" cols=\"54\" value=\""+s+"\" class=\"html-searchtext-box\"></textarea><br>");
                out.println("<input type=\"hidden\" name=\"searchtype\" value=\"MD5\">");
                out.println("<input type=\"submit\" value=\"Search\">");
                out.println("</form>");
            } else {
                out.println("<form method=\"POST\" action=\"action_Search.jsp\">");
                out.println("Protein Name: <input type=\"text\" name=\"title\" size=\"20px\"><br><br>");
                out.println("Protein sequence:<br>");
                out.println("<textarea name=\"protseq\" rows=\"5\" cols=\"54\"></textarea><br>");
                out.println("<input type=\"hidden\" name=\"searchtype\" value=\"MD5\">");
                out.println("<input type=\"submit\" value=\"Search\">");
                out.println("</form>");
            }
        
        %>
        
        
        <hr>
        
        <p>
            If you have already searched for a sequence and have a query reference number, 
            please enter it in the box below and press Retrieve:
        </p>
        
        <form method="GET" action="blast_retrieve.jsp">
            <input type="text" name="tag">
            <input type="submit" value="Retrieve">
        </form>
        <br>
        <hr>
        <br>
        <h3>Multiple Identifier Search</h3>
        <p>
            Please enter protein identifiers separated by a space. Use
            <a href="help-uniprot.jsp" title="P35249">UniProt</a> identifiers by default
            (eg P35249). Legacy <a href="help-ipi.jsp" title="IPI00018731">IPI</a> identifiers are still accepted.
        </p>
        <%
        if (m!=null) {
            out.print("<form method=\"POST\" action=\"multiname_retrieve.jsp\">");
            out.print("    <textarea name=\"names\" rows=\"5\" cols=\"54\" value=\""+m+"\" class=\"html-multitext-box\"></textarea>");
            out.print("    <br>");
            out.print("    <input type=\"submit\" value=\"Search\">");
            out.print("</form>");
        } else {
            out.print("<form method=\"POST\" action=\"multiname_retrieve.jsp\">");
            out.print("    <textarea name=\"names\" rows=\"5\" cols=\"54\"></textarea>");
            out.print("    <br>");
            out.print("    <input type=\"submit\" value=\"Search\">");
            out.print("</form>");
        }
        
        %>
    </div>
        <jsp:include page="googleAnalytics.txt" />
    </body>
</html>
