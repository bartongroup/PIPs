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
    log.println(date + "\t" + ipAddressString + "\tindex.jsp");
    log.close();
%>
<body>

    <div class="indexAlert">
        <font color="red">
            <h4>Server Maintenance Notice (28/11/2018):</h4>
                <p>This sever is currently undergoing essential maintenance and as a result searches are unavailble.</p>
        </font>
    </div>
                                                
    <div id='Alt2' class="indexSearch">
        
        <form name="tagInput" action="html_form_action.jsp" method="get">
            <b>Quick Search:</b> <a href=search.jsp>Advanced Search</a>
            <br>
            Protein Name : <font align="right">eg IPI00017381</font>
            <br><input type="text" name="Prot" maxlength="12">
            <br>
            (Currently supported identifiers include 
            <a href="help-ipi.jsp" title="IPI00018731">IPI</a>, 
            <a href="help-refseq.jsp" title="NP_002907">RefSeq</a> and 
            <a href="help-uniprot.jsp" title="P35249">UniProt</a> identifiers)

            <br>
            <br>
            <b>Additional options:</b>


            <table>
                <tr>
                    <td>Display module breakdown: <input type="checkbox" name="Modules_check" checked></td>
                </tr>
                <tr>
                    <td>
                        Minimum Score (<A HREF="help-score.jsp" TITLE="Description of Score.">?</A>): <input type="text" name="LR" size="5" value="1.0">
                    </td>
                </tr>
                <tr>
                    <td><input type="submit" value="Submit"> <input type="reset" value="Reset"></td>
                </tr>
            </table>
        </form>
        
        <hr>
        
        <form name="textInput" action="textSearch.jsp" method="get">
            <b>Text Search:</b> <a href=help-textSearch.jsp>How to use Text Search ...</a>
            <br>
            Search Term: <input type="text" name="searchTerm" maxlength="100" size="15">
            <br>
                To search multiple terms, separate each with a space, eg "replication factor".
            <br>
            <table>
                <tr>
                    <td>
                        <input type="hidden" name="page" value="1" >
                        <input type="hidden" name="division" value="25" >
                        <input type="submit" value="Submit"> <input type="reset" value="Reset">
                    </td>
                </tr>
            </table>
        </form>
    </div>
  
    <div class="indexDescription">
        <table width=100%>
            <tr>
                <td align="left"><B>What Does PIPs Do ...</B></td>
                <td align="right"><a href="HelpDoc.jsp" title="Link to Help Documentation">Help Document</a></td>
            </tr>
        </table>

        <p>
            PIPs is a database of predicted human protein-protein interactions.   The 
            predictions have been made using a naïve Bayesian classifier to calculate 
            a <A HREF="help-score.jsp" TITLE="Description of Score.">Score</A> 
            of interaction. There are 37606 interactions with a Score ≥1 indicating 
            that the interaction is more likely to occur than not to occur.
        </p>
        
        <p>
            The probability of interaction between two proteins is calculated by combining 
            different features including:
        </p>
        <center>
        <table>
            <tr>
                <td align="center"><A HREF="help-expression.jsp" TITLE="Description of gene co-expression data.">Gene Co-expression</A></td>
                <td></td>
                <td align="center"><A HREF="help-orthology.jsp" TITLE="Description of orthology data.">Orthology</A></td>
                <td></td>
                <td align="center"><A HREF="help-domain.jsp" TITLE="Description of domain co-occurrence data.">Domain Co-occurrence</A></td>
            </tr>
            <tr>
                <td align="center"><A HREF="help-expression.jsp"><img src="images/expression-diagram.png" title="Gene Co-expression" border="0"></A></td>
                <td></td>
                <td align="center"><A HREF="help-orthology.jsp"><img src="images/orthology-diagram.png" title="Orthology" border="0"></A></td>
                <td></td>
                <td align="center"><A HREF="help-domain.jsp"><img src="images/domain-diagram.png" title="Domain Co-occurrence" border="0"></A></td>
            </tr>
            <tr>
                <td align="center"><A HREF="help-localisation.jsp" TITLE="Description of co-locaisation data.">Co-localisation</A></td>
                <td></td>
                <td align="center"><A HREF="help-ptm.jsp" TITLE="Description of post-translational data.">Post Translational Modification</A></td>
                <td></td>
                <td align="center"><A HREF="help-transitive.jsp" TITLE="Description of the Transitive data.">Network Analysis (Transitive)</A></td>
            </tr>
            <tr>
                <td align="center"><A HREF="help-localisation.jsp"><img src="images/localisation-diagram.png" title="Co-localisation" border="0"></A></td>
                <td></td>
                <td align="center"><A HREF="help-ptm.jsp"><img src="images/ptm-diagram.png" title="Post Translational Modification" border="0"></A></td>
                <td></td>
                <td align="center"><A HREF="help-transitive.jsp"><img src="images/transitive-diagram.png" title="Network Analysis (Transitive)" border="0"></A></td>
            </tr>
        </table>
        </center>

    </div>
    
    <div class="indexReference">
        <B>If you use this server in your work please cite:</B>
        <p>
            McDowall, MD, Scott, MS and Barton, GJ <b>PIPs: Human protein-protein interactions 
            prediction database</b> <i>Nucleic Acids Research</i> <b>37</b>:D651-D656 <b>2009</b>, 
            <a href="http://nar.oxfordjournals.org/cgi/content/abstract/gkn870" title="Link to abstract at NAR">Abstract</a>,
            doi: <a href="http://dx.doi.org/10.1093/nar/gkn870" title="DOI: Link to Abstract">10.1093/nar/gkn870</a>.
        </p>
        
        <p>
            Scott, MS and Barton, GJ <b>Probabilistic prediction and ranking of human 
            protein-protein interactions</b> <i>BMC Bioinformatics</i> <b>2007 8</b>:239-260 
            <a href="http://www.biomedcentral.com/1471-2105/8/239/abstract" title="Link to 
            abstract at BMC Bioinformatics">Abstract</a>
        </p>
    </div>

<jsp:include page="googleAnalytics.txt" />

</body>
</html>
