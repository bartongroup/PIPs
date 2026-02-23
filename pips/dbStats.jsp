<%@ page contentType="text/html"%>
<%@ page pageEncoding="UTF-8"%>
<%@ page language="java" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.Collator.*" %>
<%@ page import="java.security.*" %>
<%@ page import="java.util.*" %>
<%@ page import="java.io.*" %>
<%@ page import="org.apache.tomcat.*" %>

<!DOCTYPE HTML PUBLIC "-//W3C//DTD HTML 4.01//EN">

<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>PIPs: Human Protein-Protein Interaction Prediction</title>
        <LINK REL=stylesheet HREF="style.css" TYPE="text/css">
        <SCRIPT type="text/javascript" >
            var newwindow;
            function poptastic(url, h, w) {
                newwindow=window.open(url,'name', 'height='+h+',width='+w+',left=100, top=100, status=no');
                if (window.focus) {newwindow.focus()}
            }
        </SCRIPT>
    </head>


    
    <a name="top"></a>
    
<jsp:include page="headerHelpDoc.txt" />
<jsp:useBean id="protS" scope="session" class="PIPs.ProtSeqbean" />
<jsp:setProperty name="protS" property="*" />
<jsp:useBean id="pip" scope="session" class="PIPs.PIPbean" />

 <div class="mainPage">
     <b>PIPs Database Statistics and Datasets For Download</b>
     <p>
         Details of the interactions that are within the database.
     </p>
     
     <b>Number of Predicted Interactions</b>
     <p>
         The number of interactions with <A HREF="help-score.jsp" TITLE="Description of Score.">Score</A> above various cut off points.
     </p>
     <p>
         Download files use UniProt accessions where available, with legacy IPI accessions retained as fallback.
     </p>
     <center>
     <table border="1">
         <TR>
             <TH><A HREF="help-score.jsp" TITLE="Description of Score.">Score</A> Cut Off</TH>
             <TH>Number of interactions with a Score >= cut off Score</TH>
             <TH></TH>
             <TH></TH>
         </TR>
         <TR>
             <TD>0.25</TD>
             <TD>79441</TD>
             <TD><A HREF="predictedInteractions.jsp?lr=0.25&page=1&division=25">Browse</A></TD>
             <TD>
                 <A HREF="downloads/PredictedInteractions100.txt">Download</A>
                 (<A HREF="help-download.jsp">?</A>)
             </TD>
         </TR>
         <TR>
             <TD>1.0</TD>
             <TD>37606</TD>
             <TD><A HREF="predictedInteractions.jsp?lr=1&page=1&division=25">Browse</A></TD>
             <TD>
                 <A HREF="downloads/PredictedInteractions400.txt">Download</A>
                 (<A HREF="help-download.jsp">?</A>)
             </TD>
         </TR>
         <TR>
             <TD>2.5</TD>
             <TD>25598</TD>
             <TD><A HREF="predictedInteractions.jsp?lr=2.5&page=1&division=25">Browse</A></TD>
             <TD>
                 <A HREF="downloads/PredictedInteractions1000.txt">Download</A>
                 (<A HREF="help-download.jsp">?</A>)
             </TD>
         </TR>
         <TR>
             <TD>25</TD>
             <TD>5394</TD>
             <TD><A HREF="predictedInteractions.jsp?lr=25&page=1&division=25">Browse</A></TD>
             <TD>
                 <A HREF="downloads/PredictedInteractions10000.txt">Download</A>
                 (<A HREF="help-download.jsp">?</A>)
             </TD>
         </TR>
         <TR>
             <TD>250</TD>
             <TD>1232</TD>
             <TD><A HREF="predictedInteractions.jsp?lr=250&page=1&division=25">Browse</A></TD>
             <TD>
                 <A HREF="downloads/PredictedInteractions100000.txt">Download</A>
                 (<A HREF="help-download.jsp">?</A>)
             </TD>
         </TR>
         <TR>
             <TD>2500</TD>
             <TD>498</TD>
             <TD><A HREF="predictedInteractions.jsp?lr=2500&page=1&division=25">Browse</A></TD>
             <TD>
                 <A HREF="downloads/PredictedInteractions1000000.txt">Download</A>
                 (<A HREF="help-download.jsp">?</A>)
             </TD>
         </TR>
     </table>
     </center>
     <br>
     
     <b>Overlap with other databases</b>
     <p>
         Calculations are made based on fixed datasets from databases at the time when the predictions
         were made.   Download dates of the databases used are also listed.
     </p>
     <center>
     <table border=1>
         <TR>
             <TH>Database</TH>
             <TH>Date</TH>
             <TH>Common Interactions</TH>
             <TH></TH>
             <TH></TH>
         </TR>
         <TR>
             <TD><A HREF="http://www.hprd.org" TITLE="Link to HPRD">HPRD</A> (06/2006)</TD>
             <TD>12/07/2006</TD>
             <TD>2814</TD>
             <TD><A HREF="commonInteractions.jsp?db=hprd&page=1&division=25">Browse</A></TD>
             <TD>
                 <A HREF="downloads/CommonInteractionsHPRD.txt">Download</A>
                 (<A HREF="help-download.jsp">?</A>)
             </TD>
         </TR>
         <TR>
             <TD><A HREF="http://dip.doe-mbi.ucla.edu/dip" TITLE="Link to DIP">DIP</A></TD>
             <TD>06/04/2006</TD>
             <TD>110</TD>
             <TD><A HREF="commonInteractions.jsp?db=dip&page=1&division=25">Browse</A></TD>
             <TD>
                 <A HREF="downloads/CommonInteractionsDIP.txt">Download</A>
                 (<A HREF="help-download.jsp">?</A>)
             </TD>
         </TR>
         <TR>
             <TD><A HREF="http://bond.unleashedinformatics.com" TITLE="Link to BIND">BIND</A> (v3.2)</TD>
             <TD>12/04/2006</TD>
             <TD>370</TD>
             <TD><A HREF="commonInteractions.jsp?db=bind&page=1&division=25">Browse</A></TD>
             <TD>
                 <A HREF="downloads/CommonInteractionsBIND.txt">Download</A>
                 (<A HREF="help-download.jsp">?</A>)
             </TD>
         </TR>
         <TR>
             <TD><A HREF="http://ophid.utoronto.ca/ophid" TITLE="Link to OPHID">OPHID</A></TD>
             <TD>06/04/2006</TD>
             <TD>1379</TD>
             <TD><A HREF="commonInteractions.jsp?db=ophid&page=1&division=25">Browse</A></TD>
             <TD>
                 <A HREF="downloads/CommonInteractionsOPHID.txt">Download</A>
                 (<A HREF="help-download.jsp">?</A>)
             </TD>
         </TR>
         <TR>
             <TD COLSPAN="2">Total Common</TD>
             <TD>3391</TD>
             <TD><A HREF="commonInteractions.jsp?db=all&page=1&division=25">Browse</A></TD>
             <TD>
                 <A HREF="downloads/CommonInteractionsALL.txt">Download</A>
                 (<A HREF="help-download.jsp">?</A>)
             </TD>
         </TR>
         <TR>
             <TD COLSPAN="2">Total Unique to PIPs</TD>
             <TD>34215</TD>
             <TD></TD>
             <TD>
                 <A HREF="downloads/UniqueInteractionsPIPs.txt">Download</A>
                 (<A HREF="help-download.jsp">?</A>)
             </TD>
         </TR>
     </table>
     </center>
 </div>
 <jsp:include page="googleAnalytics.txt" />
 </body>
</html>
