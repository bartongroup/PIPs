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
<jsp:useBean id="log" scope="page" class="PIPs.loggingDetails" />

<%
    SimpleDateFormat formatter = new SimpleDateFormat("dd/MM/yyyy H:mm:ss.SSS");
    String date = formatter.format(System.currentTimeMillis());
    //String ipAddressString = System.getenv("HTTP_X_FORWARDED_FOR");
    //String[] ipAddressList = ipAddressString.split(",");
    //String ipAddressString = request.getRemoteAddr();
    String ipAddressString = "";
    /*if (request.getHeader("HTTP_X_FORWARDED_FOR") == null) {
        ipAddressString = request.getRemoteAddr();
    } else {
        ipAddressString = request.getHeader("HTTP_X_FORWARDED_FOR");
    }*/
    
    //HttpServletRequest req;
    
    String addr = log.addr;
    String host = log.host;
    PrintWriter log = new PrintWriter(new BufferedWriter(new FileWriter(
                    "/usr/local/tomcat/logs/www-pips-AccessLog.txt", true)));
    log.println(date + "\t" + addr + "\t" + host + "\tindex.jsp");
    log.close();
%>

    <div id='Alt2' class="indexSearch">
        
            <form name="input" action="html_form_action.jsp" method="get">
                <b>Quick Search:</b> <a href=search.jsp>Advanced Search</a>
            <br>
            Protein Name : <font align="right">eg IPI00017381</font>
            <br><input type="text" name="Prot" maxlength="11">
            <br>
            (Currently supported identifiers include 
            <a href="http://www.ebi.ac.uk/IPI/IPIhelp.html" title="IPI00018731">IPI</a>, 
            <a href="http://www.ncbi.nlm.nih.gov/RefSeq/" title="NP_002907">RefSeq</a> and 
            <a href="http://www.ebi.uniprot.org/index.shtml" title="P35249">UniProt</a> identifiers)
            
            <br>
            <input type="radio" name="Interactions" value="All">
            All predicted interactions
            
        <br>
        <hr>
        <b>Additional options:</b>
        
        
        <table>
            <tr>
                <td>Display likelihood ratios for all modules</td>
                <td><input type="checkbox" name="Modules_check"></td>
            </tr>
            <tr>
                <td>
                    Change minimum likelihood ratio: <input type="text" name="LR" size="5">
                </td>
            </tr>
            <tr>
                <td><input type="submit" value="Submit"> <input type="reset" value="Reset"></td>
            </tr>
        </table>
        </form>
    </div>
  
    <div class="indexDescription">
        <p>
            The PIPs database is a collection of predicted protein-protein interaction 
            that have been calculated for human proteins using naive Bayes networks.
        </p>
        
        <p>
            All the predicted interactions can be browsed by selecting the All
            Predicted Interactions radio button and clicking Advanced Search, or using the 
            Quick Search box (left) to return a specific protein by inserting an 
            IPI, RefSeq or UniProt reference. If you would like to search for 
            interactions using a protein sequence, then click 
            <a href=search.jsp>here</a>.
        </p>
        
        <p>
            Please refer to the <a href="HelpDoc.jsp">help document</a> for further 
            information.
        </p>
    </div>
    
    <div class="indexReference">
        <B>References / Information</B>
        <p>
            Scott, MS and Barton, GJ <b>Probabilistic prediction and ranking of human 
            protein-protein interactions</b> <i>BMC Bioinformatics</i> <b>2007 8</b>:239-260 
            <a href="http://www.biomedcentral.com/1471-2105/8/239/abstract">Abstract</a>
        </p>
    </div>

</html>
