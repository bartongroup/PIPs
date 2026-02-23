<%@ page contentType="text/html"%>
<%@ page pageEncoding="UTF-8"%>
<%@ page language="java"%>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.Collator.*" %>
<%@ page import="java.security.*" %>
<%@ page import="java.util.*" %>
<%@ page import="java.io.*" %>
<%@ page import="org.apache.tomcat.*" %>

<jsp:include page="header.txt" />
<jsp:useBean id="protS" scope="session" class="PIPs.ProtSeqbean" />
<jsp:setProperty name="protS" property="*" />
<jsp:useBean id="pip" scope="session" class="PIPs.PIPbean" />

   
    <div id='Alt2' class="indexSearch">
        
            <form name="input" action="htmlActionForm.jsp" method="get">
                <b>Quick Search:</b> <a href=search.jsp>Advanced Sequence Search</a>
            <br>
            Protein Name : <font align="right">eg P35249</font>
            <br><input type="text" name="Prot">
            <br>
            (Supported identifiers include
            <a href="http://www.ebi.uniprot.org/index.shtml" title="P35249">UniProt</a> (default),
            <a href="http://www.ncbi.nlm.nih.gov/RefSeq/" title="NP_002907">RefSeq</a> and legacy
            <a href="http://www.ebi.ac.uk/IPI/IPIhelp.html" title="IPI00018731">IPI</a> identifiers)
            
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
                <td>Change minimum likelihood ratio (default 400)</td>
                <td><input type="checkbox" name="LR_check"></td>
            </tr>
            <tr>
                <td>
                    -- Value to use: <input type="text" name="LR" size="5">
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
            Predicted Interactions radio button and clicking Search, or using the 
            Quick Search box (left) to return a specific protein by inserting a
            UniProt, RefSeq or legacy IPI reference. If you would like to search for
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
