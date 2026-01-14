<%@ page contentType="text/html"%>
<%@ page pageEncoding="UTF-8"%>
<%@ page language="java"%>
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
     <b>PIPs Update History</b>
     <CENTER>
     <TABLE BORDER="1">
         <TR>
             <TH>
                 Date
             </TH>
             <TH>
                 Description of Updates
             </TH>
         </TR>
         
         <TR>
             <TD>
                 12/09/2008
             </TD>
             <TD>
                 Release of v1.1 of the PIPs database webserver. New features and improvements:
                 <UL>
                     <LI>
                         Text query search feature alllowing searching of the protein descriptions and the 
                         ability to exclude specified search terms from the results.
                     </LI>
                     <LI>
                         Improved Statistics page so that interactions can be browsed or downloaded.
                     </LI>
                     <LI>
                         Improved presentation for Summary of Interactions and Summary of Evidence pages.
                     </LI>
                     <LI>
                         Alteration of the style of the website so that it is websafe across multiple browsers.
                     </LI>
                     <LI>
                         New help pages to provide a more informed experience for the user.
                     </LI>
                 </UL>
             </TD>
         </TR>
         
         <TR>
             <TD>
                 15/08/2008
             </TD>
             <TD>
                 Release of v1.0 of the PIPs database webserver.   Features include:
                 <UL>
                     <LI>Search using IPI, RefSeq or UniProt identifiers</LI>
                     <LI>Search using protein sequence of batch searching of IPI identifiers</LI>
                     <LI>Summary of interactions and Scores for a queried protein</LI>
                     <LI>Summary of the evidence used to predict interaction between a protein
                     pair</LI>
                     <LI>Summary of a protein including number of predicted interactions, sequence
                     and links to external databases.</LI>
                     <LI>Java applet to view the local topology of the network around a query 
                     protein</LI>
                     
                 </UL>
             </TD>
         </TR>
         
         <TR>
             <TD>
                 05/07/2007
             </TD>
             <TD>
                 Release of v0.1 of the PIPs database webserver. Features include:
                 <UL>
                     <LI>Search using IPI, RefSeq or UniProt identifiers</LI>
                     <LI>Summary of interactions and Scores for a queried protein</LI>
                 </UL>
             </TD>
         </TR>
     </TABLE>
     </CENTER>
     <br>
 </div>
 <jsp:include page="googleAnalytics.txt" />
 </body>
</html>
