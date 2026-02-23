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
    

    <script language="javascript">
        <!--
            function mnZskcVRxyWiTiU() {
                /* Munged addy code - YOU CAN EDIT COMMENT THIS TAG BETWEEN THE TWO STARS */ 
                var gUKYtlCasIfMlfK=["119","x77","x77","x2d","112","105","112","115","x40","x63","x6f","x6d","x70","98","105","x6f","x2e","100","x75","110","100","x65","101","x2e","x61","x63","x2e","x75","x6b"];
                var XmWNOMZrBcpmezO=[" "];
                var OOQlFifwzaVPxZN=["119","119","x77","45","112","105","x70","115","64","99","111","x6d","112","98","x69","111","46","x64","117","x6e","x64","101","101","46","x61","x63","x2e","x75","107"];
                document.write("<a href=\"&#x6d;&#97;&#x69;&#x6c;&#x74;&#x6f;&#00058;");
                for (i=0; i<gUKYtlCasIfMlfK.length; i++) document.write("&#"+gUKYtlCasIfMlfK[i]+";");
                for (i=0; i<XmWNOMZrBcpmezO.length; i++) document.write(XmWNOMZrBcpmezO[i]);
                document.write("\">");
                for (i=0; i<OOQlFifwzaVPxZN.length; i++) document.write("&#"+OOQlFifwzaVPxZN[i]+";");
                document.write('</a>');
                /* Munged addy code - YOU CAN EDIT COMMENT THIS TAG BETWEEN THE TWO STARS */
            }
        //-->
    </script>


    
    <a name="top"></a>
    
<jsp:include page="headerHelpDoc.txt" />
<jsp:useBean id="protS" scope="session" class="PIPs.ProtSeqbean" />
<jsp:setProperty name="protS" property="*" />
<jsp:useBean id="pip" scope="session" class="PIPs.PIPbean" />

 <div class="mainPage">
     <b>Help Documentation</b>
     <p>
         <ul>
             <li><a href="#contacts">Contacts</a>
             <li><a href="#qs">Quick Search</a>
             <li><a href="#pss">Protein Sequence Search</a>
             <li><a href="#bs">BLAST Search</a>
             <li><a href="#mps">Multiple Protein Search</a>
             <li><a href="#pi">Table of Protein Interactions</a>
             <li><a href="#e">Evidence of Interaction</a>
             <li><a href="#ps">Protein Summary</a>
             <li><a href="#pnv">Protein Network Viewer</a>
         </ul>
         (Click on the thumbnail diagrams to view a larger version of the image.)
     </p>
     <hr>
     <table>
         <tr><td colspan="2"><a name="contacts"></a></td></tr>
         <tr>
             <td colspan="2">
                 <b>Contact Details</b>
                 <p>
                     If you have any problems or queries with this website, please send an email to 
                        <script language="javascript">
                        <!--
                        /* Munged addy code - YOU CAN EDIT COMMENT THIS TAG BETWEEN THE TWO STARS */ 
                        mnZskcVRxyWiTiU();
                        /* Munged addy code - YOU CAN EDIT COMMENT THIS TAG BETWEEN THE TWO STARS */
                        //-->
                        </script>.
                 </p>
                 <p>Thank you</p>
                 <br>
                 <p>
                     <a href="#top">Back to top</a>
                 </p>
             </td>
         </tr>
         <tr><td colspan="2"><a name="qs"></a><hr></td></tr>
         <tr>
             <td><A href="javascript:poptastic('image.jsp?Image=QuickSearch', 498, 298);"><img src="images/QuickSearch.png" title="Quick Search"></A></td>
             <td>
                 <b>Quick Search</b>
                 <p>
                     With Quick Search on the main page you can enter either a UniProt (eg P35249),
                     RefSeq (eg NP_002907) or legacy IPI (eg IPI00017381) value to reference a protein within the
                     database.   Once you have clicked search you will be returned with the <a href="#pi">Protein
                     Interactions</a> results page.
                 </p>
                 <p>
                     There are extra options that are also available to filter the  
                     results that are returned.   These options include:
                     <ul>
                         <li>Displaying all contributions to the Score by each module.
                         <li>Altering the minimum Score that is used to select interactions. 
                         The default is set to 1.
                     </ul>
                 </p>
                 <p>
                     There is also a text search feature allowing searches based on the name or description 
                     of the protein to help locate the required protein.
                 </p>
                 
                 <B>Query Syntax</B>
                <P>
                    <UL>
                        <LI>Each term within the query should be separated by a space.</LI>
                        <LI>Each term must have a length &ge; 3</LI>
                        <LI>Use the minimum common string that you wish to seach for (eg to search for "factor" and 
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
                 
                 <br>
                 <p>
                     <a href="#top">Back to top</a>
                 </p>
             </td>
         </tr>
         <tr><td colspan="2"><a name="pss"></a><hr></td></tr>
         <tr>
             <td><A href="javascript:poptastic('image.jsp?Image=AdvancedSearch', 475, 787);"><img src="images/AdvancedSearch.png" title="Protein Sequence Search"></A></td>
             <td>
                 <b>Protein Sequence Search</b>
                 <p>
                     If you have a sequence for a protein, but don't have a valid 
                     accession, you can enter the sequence in the text box, giving it with a label 
                     and have it searched against the sequences that are in the database.
                 </p>
                 <p>
                     Initially an exact sequence match is done.   If this does not provide any results 
                     then you can submit the sequence to be aligned against all human protein sequences 
                     using <a href="#bs">BLASTp</a>.   From this you are given a unique reference key (e.g. P61417022). 
                     This unique key can be entered in the lower box to retrieve BLAST results from a 
                     previous request or one that you are returning to after waiting for the results.
                 </p>
                 <br>
                 <p>
                     <a href="#top">Back to top</a>
                 </p>
             </td>
         </tr>
         <tr><td colspan="2"><a name="bs"></a><hr></td></tr>
         <tr>
             <td>
                 <A href="javascript:poptastic('image.jsp?Image=BlastSequence', 209, 796);"><img src="images/BlastSequence.png" title="Blast Sequence"></A><br>
                 <A href="javascript:poptastic('image.jsp?Image=RetrieveResults', 304, 819);"><img src="images/RetrieveResults.png" title="Retrieve Results"></A><br>
                 <A href="javascript:poptastic('image.jsp?Image=BlastResults', 598, 806);"><img src="images/BlastResults.png" title="Blast Results"></A><br>
                 <A href="javascript:poptastic('image.jsp?Image=RetrieveResults2', 340, 787);"><img src="images/RetrieveResults2.png" title="Waiting For BLAST Results"></A><br>
             </td>
             <td>
                 <b>BLAST Search</b>
                 <p>
                     If your sequence does not match any that are currently in the database you are 
                     presented with a box to submit your sequence to a BLAST search.   This should find
                     any homologs of your protein that are in the database.
                 </p>
                 <p>
                     Once your sequence has been submitted to BLAST you are presented with a page to 
                     retrieve your results.   If you want to get them now, click on the Retrieve Results
                     button.   If not take a note of your reference tag, as this can be entered on the 
                     Search page to collect previously processed results results.
                 </p>
                 <p>
                     If you have requested to retrieve your results they will be presented in a table 
                     listing your reference tag, the protein name, the percentage Identity, alignment length
                     and e-Value as calculated by BLAST along with the number of predicted interactions
                     greater than the selected Scores.   The values in these columns link you through to
                     those interactions.
                 </p>
                 <p>
                     If your BLAST results are not ready for collection, the page will refresh every 10 
                     seconds until the results are ready for collection.   There is also the option
                     to force a refresh of the page.
                 </p>
                 <br>
                 <p>
                     <a href="#top">Back to top</a>
                 </p>
             </td>
         </tr>
         <tr><td colspan="2"><a name="mps"></a><hr></td></tr>
         <tr>
             <td>
                 <A href="javascript:poptastic('image.jsp?Image=MultipleIdentifierSearch1', 265, 788);"><img src="images/MultipleIdentifierSearch1.png" title="Multiple identifier search box"></A><br>
                 <A href="javascript:poptastic('image.jsp?Image=MultipleIdentifierSearch2', 369, 787);"><img src="images/MultipleIdentifierSearch2.png" title="Results page"></A><br>
             </td>
             <td>
                 <b>Multiple Protein Search</b>
                 <p>
                     For a multiple protein search, insert the UniProt identifier for each protein separated by a single
                     space into the box provided (image top left) on the search page.   Then click Search.
                 </p>
                 <p>
                     You will be returned with a results page that lists all of the sequences that you 
                     have entered (image botton left).   If data relating to your sequence has been found then a link to the 
                     Protein Identifier page will be highlighted and the number of predicted interactors at
                     pre-set Score cut-offs will be listed.   These link through to a table showing 
                     the protein and the predicted proteins that it interacts with at the specified minimum interaction
                     score.
                 </p>
                 <br>
                 <p>
                     <a href="#top">Back to top</a>
                 </p>
             </td>
         </tr>
         <tr><td colspan="2"><a name="pi"></a><hr></td></tr>
         <tr>
            <td>
                 <A href="javascript:poptastic('image.jsp?Image=html_form_action', 1748, 893);"><img src="images/html_form_action.png" title="Predicted Interactions Results Page"></A>
            </td>
            <td>
                <b>Table of Protein Interactions</b>
                <p>
                    Once your protein has been identified within the database, all proteins that have a
                    predicted interaction with that protein are listed in a table shown top left. The normal
                    results will just show your protein, the protein it is predicted to interact with and
                    the final Score for that interaction.   A flag is also displayed to identify if
                    that interaction is present in external databases (BIND, DIP, HPRD or OPHID).
                </p>
                <p>    
                    If you selected "Displaying module breakdown" from the quick
                    search box then you will get the indiviual scores for all of the predictive
                    modules along with the total Score.
                </p>
                <p>
                    Clicking on the protein identification name (e.g. RFC4) links to a page providing
                    more details about that protein, including sequence, number of interactions with that 
                    protein and links to external databases.
                </p>
                <p>
                    Clicking on the Evidence link generates a page that details the information that was 
                    used to calculate the Score value.
                </p>
                <br>
                 <p>
                     <a href="#top">Back to top</a>
                 </p>
            </td>
         </tr>
         <tr><td colspan="2"><a name="e"></a><hr></td></tr>
         <tr>
             <td>
                 <A href="evidence.jsp?Prot=P62308&Prot1=6795&Prot2=6800&Interactions=Prot&LR=1&modules=on" TITLE="Example Evidence of Iteraction (Webpage)"><img src="images/Evidence.png" title="Evidence Summary"></A><br>
             </td>
             <td>
                 <b>Evidence of Interaction</b>
                 <p><b>
                     Due to the size of the page, the image (left) links to an example Evidence of 
                     Interaction webpage rather than an image.
                 </b></p>
                 <p>
                     This page provides the details about the evidence that was used to calculate the Total
                     Score for a protein-protein pair.   The prediction of protein-protein 
                     interaction is calculated using a naive Bayesian classifier.   The features that are 
                     used to calculate the likelihood of interaction include gene co-expression, orthology
                     to proteins that are known to interact, a combined feature set and a topology module.   
                     The combined feature set includes information about co-occurrence of domains, 
                     post-translational modifications (PTMs) and co-localisation.
                 </p>
                 <p>
                     The page is split into three columns.   The first column is the feature, the second 
                     column is the evidence provided by that feature set.   
                     The third column shows the score based on the evidence provided.
                     For the co-occurrence of domains, post translational modifications and co-localisation
                     there is only a single score for the three features as these are all part of
                     the combined feature set.
                 </p>
                 
                 <b>Features</b>
                 <p>
                     <b><A HREF="help-expression.jsp" TITLE="Description of Expression Data">Gene Co-expression</A></b>:
                     Shows the Pearson's correlation of co-expression over a range 
                     of conditions for a protein pair.
                 </p>
                 <p>
                     <b><A HREF="help-orthology.jsp" TITLE="Description of Orthology Data">Orthology</A></b>:
                     Lists orthologous interactions for a protein pair. An orthologous 
                     interaction is when two proteins in one species are inferred to interact due to a 
                     homologous pair of proteins in a second species being identified as interacting.
                 </p>
                 <p>
                     <b><A HREF="help-domain.jsp" TITLE="Description of Domain Data">Domains</A></b>:
                     Provides a list of the domains that are present in each of the proteins.
                     Chi square scores for the co-occurrence of the domains are also provided, are also 
                     highlighted if the domains are present in one or the other protein or if present in 
                     both proteins.
                 </p>
                 <p>
                     <b><A HREF="help-ptm.jsp" TITLE="Description of PTM Data">Post-Translational Modifications</A></b>:
                     Lists the PTMs present in both proteins and the 
                     residue number of where they occur.
                 </p>
                 <p>
                     <b><A HREF="help-localisation.jsp" TITLE="Description of Localisation Data">Localisation</A></b>:
                     Lists where the proteins have been annotated to be localised to in
                     the cell.
                 </p>
                 <p>
                     <b><A HREF="help-transitive.jsp" TITLE="Description of Transitive Data">Local Network Topology (Transitive Score)</A></b>:
                     Uses the network topology calculated from 
                     gene co-expression, orthology and the combined feature set to predict interaction.   
                     The score for interaction is based on a protein pair having a common set of interactions
                     with other proteins.   In the table it lists the common interactors between the protein pair
                     and the scores between the protein and the common interactor.   The scores 
                     listed are those output by the transitive module and not the Total Score value.
                 </p>
                 
                 <B>Example</B>
                 <P>
                     The figure (left) shows the evidence for the prediction of interaction between SNRPG and SNRPD3.
                     The Expression section reports that there is a high Pearson’s correlation of 0.93 between the 
                     expression of the two genes as studied in the 
                     <A HREF="http://www.ncbi.nlm.nih.gov/sites/entrez?db=gds&cmd=search&term=GDS596" TITLE="Link to NCBI GEO website">GDS596</A> 
                     dataset from the 
                     <A HREF="http://www.ncbi.nlm.nih.gov/geo/" TITLE="Link to NCBI GEO">NCBI GEO</A> 
                     database.  The Orthology section shows the orthologous proteins from <I>S. cerevisiae</I>, 
                     <I>C. elegans</I> and <I>D. melanogaster</I> as judged by the 
                     <A href="http://inparanoid.sbc.su.se/cgi-bin/index.cgi" title="Link to InParanoid">Inparalog score</A>
                     and highlights the fact that interactions have been documented only in <I>S. cerevisiae</I>, 
                     whilst in <I>C. elegans</I> and <I>D. melanogaster</I> the genes have been observed, but no 
                     studies have been performed to confirm an interaction.  Links to 
                     <A HREF="http://www.ncbi.nlm.nih.gov/pubmed/"  TITLE="Link to PubMed">PubMed</A>
                     are included to allow further exploration of the evidence on which the prediction is based.   
                     The information required by the combined module covers three sections.   
                     The Domains section, lists the domains that are present in each protein along with a Chi-square 
                     score for the co-occurrence of the two domains within the protein pair.   For 
                     post-translational modifications is a list of modifications and the source of the information 
                     is shown.   The Localisation 
                     section shows that both SNRPG and SNRPD3 have been annotated by the HPRD as localising within the 
                     nucleus of the cell.   The Transitive module makes predictions based on the local predicted 
                     network topology by using the interaction score calculated based on only the Expression, Orthology 
                     and Combined modules.   The Transitive module considers all the common interactors for SNRPG and 
                     SNRPD3 that have an score interaction &ge;0.025, of which there are 236 in total.  The table gives 
                     a list of the predicted interactors that have a current interaction score &ge;0.025, along with their 
                     names and the interaction score between SNRPG and the common interactor and SNRPD3 and the common 
                     interactor.   For example, both SNRPG and SNRPD3 have a calculated interaction scores of 2.07E3 
                     and 3.41E3, respectively, with the common interactor SNRPD1.
                 </P>
                 <br>
                 <p>
                     <a href="#top">Back to top</a>
                 </p>
             </td>
         </tr>
         <tr><td colspan="2"><a name="ps"></a><hr></td></tr>
         <tr>
             <td>
                 <A href="javascript:poptastic('image.jsp?Image=Identifier', 1258, 743);"><img src="images/Identifier.png" title="Protein Summary"></A><br>
             </td>
             <td>
                 <b>Protein Summary</b>
                 <p>
                     This page is linked to by clicking on a protein name from the predicted interactions
                     results table, if an exact sequence match is found in a protein sequence search or from
                     the protein name from the BLAST results page.
                 </p>
                 <p>
                     The table lists the protein name and extended descriptive name, external database 
                     reference tags (UniProt, RefSeq, HPRD, legacy IPI and Entrez) and the protein sequence. It
                     also has a break down of the number of predicted interactions in relation to different
                     interaction score cutoff points, the values of which link through to the Protein 
                     Interactions results table with the respective cutoff point.
                 </p>
                 <br>
                 <p>
                     <a href="#top">Back to top</a>
                 </p>
             </td>
         </tr>
         <tr><td colspan="2"><a name="pnv"></a><hr></td></tr>
         <tr>
             <td>
                 <A href="javascript:poptastic('image.jsp?Image=ViewInteractionNetwork1', 331, 743);"><img src="images/ViewInteractionNetwork1.png" title="Create Network ..."></A><br>
                 <A href="javascript:poptastic('image.jsp?Image=ViewInteractionNetwork2', 353, 518);"><img src="images/ViewInteractionNetwork2.png" title="Security Warning"></A><br>
                 <A href="javascript:poptastic('image.jsp?Image=ViewInteractionNetwork3', 1008, 1045);"><img src="images/ViewInteractionNetwork3.png" title="Interaction Network"></A><br>
             </td>
             <td>
                 <b>Protein Network Viewer</b>
                 <p>
                     To aid users in being able to visualise the network of predicted protein-protein 
                     interactions, there is a Java Web Start application that allows you to view the identified
                     protein and its interacting neighbours.
                 </p>
                 <p>
                     From the <a href="#ps" title="Description of Protein Summary page">Protein Summary</a> 
                     page, there is a section to "View the Interaction Network".   Here you can:
                     <OL>
                         <li>Set the minimum Score that you would like to limit the neighbours to.
                         <li>Set the network depth
                         <li>Specify if single interacting proteins should be included
                     </OL>
                     The Score can be &ge; 1.   The higher the value, the greater the 
                     confidence that the predicted protein interacts with the main protein.
                 </p>
                 <p>
                     If the network depth is set to 1, then it will bring back only the interacting proteins
                     of the current protein.   If the depth is set to 2 then it will bring back all of the proteins 
                     that interact with the current protein provided the interactions have a score greater than the set 
                     minimum.
                 </p>
                 <p>
                     When viewing a protein interaction network with a depth greater than 1, selecting "No" will
                     allow you to view only interacting proteins that have more than 1 interaction.
                 </p>
                 <p>
                     Once you have decided on the parameters for the network, click "Create Network ...". 
                     This will launch the web application.   You will need to click "Run" when you are presented
                     with the security warning.   When the application has loaded you can view the network, but 
                     also perform the following manipulations on the diagram:
                     <OL>
                         <LI>When Mouse Mode Transform is selected you are able to click and drag the whole 
                         network to move it around the window.
                         <LI>When Mouse Mode Picker is selected you are able to click on individual proteins, 
                         or highlight groups of nodes, then click and drag them about the window to rearrange
                         them into the required geometry.
                         <LI>Using either the plus (+) and minus (-) button or the scroll wheel on your mouse,
                         you can zoom in and out of the network.
                     </OL>
                     Once you have an image that you want, you can then save it as a PNG file.   You are also 
                     able to download the adjacency table (a table that associates all the proteins in the 
                     network) so that you can load it into your graph viewing program of choice.
                 </p>
                 <p>
                     The application requires Java 1.5 or greater to run and uses Java WebStart to load.   If you
                     are having difficulties please view the respective help pages at Sun Microsystems for further 
                     information about Java:
                     <OL>
                         <LI><A HREF="http://www.java.com/en/download/" TITLE="Link to Download the latest version of Java">Java Download page</A></LI>
                         <LI><A HREF="http://java.com/en/download/faq/5000070700.xml" TITLE="Link to java.com Help pages for Java Web Start">Java Web Start</A></LI>
                     </OL>
                 </p>
                 <br>
                 <p>
                     <a href="#top">Back to top</a>
                 </p>
             </td>
         </tr>
     </table>
     <br>
 </div>
<jsp:include page="googleAnalytics.txt" />
</body>
</html>
