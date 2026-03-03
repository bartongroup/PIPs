<%@ page contentType="text/html"%>
<%@ page pageEncoding="UTF-8"%>
<%@ page language="java" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.*" %>
<%@ page import="java.text.Collator.*" %>
<%@ page import="java.security.*" %>
<%@ page import="java.util.*" %>
<%@ page import="java.io.*" %>

<jsp:useBean id="sanitize" scope="session" class="PIPs.sanitizeInput" />

<jsp:include page="header.txt" />

        <div class="protInfo">
            <%
            //Check the JDBC modules exist
            try {
                Class.forName("com.mysql.jdbc.Driver");
            } catch(ClassNotFoundException msg) {
                out.println("Error loading driver: " + msg.getMessage());
            }
            
            //Create connection
            try {
                Connection connection = DriverManager.getConnection("jdbc:mysql://" + System.getenv("DB_HOST") + ":" + System.getenv("DB_PORT") + "/" + System.getenv("DB_NAME") + "?allowPublicKeyRetrieval=true&useSSL=false", System.getenv("DB_USER"), System.getenv("DB_PASSWORD"));
                Statement statement = connection.createStatement();
                String protID = sanitize.cleanProtID(request.getParameter("ID"));
                String modules = sanitize.cleanMod(request.getParameter("modules"));
                String Interactions = sanitize.cleanInteractions(request.getParameter("Interactions"));
                
                /*out.println("protID: " + protID);
                out.println("modules: " + modules);
                out.println("Interactions: " + Interactions);*/
                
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
                log.println(date + "\t" + ipAddressString + "\tIdentifier.jsp\t" + protID);
                log.close();
                
                //Set up query
                ResultSet dbLinks;
                
                //SQL strings
                String sqlProtIPI = "select Name, Accession from Protein where ID="+protID;
                String sqlProtDesc = "select distinct(DB_Object_Name.Name) from DB_Object_Name, GOgene_association where DB_Object_Name.id=GOgene_association.DB_Object_Name_id and GOgene_association.Protein_id="+protID;
                String sqlProtIntCount = "select * from Protein_InteractionCount where Protein_ID="+protID;
                String sqlProtIntCountOtherBIND = "select count(distinct Protein1_ID, Protein2_ID) from Interaction where (Protein1_ID="+protID+" or Protein2_ID="+protID+") and source=\"BIND\"";
                String sqlProtIntCountOtherDIP = "select count(distinct Protein1_ID, Protein2_ID) from Interaction where (Protein1_ID="+protID+" or Protein2_ID="+protID+") and source=\"DIP\"";
                String sqlProtIntCountOtherHPRD = "select count(distinct Protein1_ID, Protein2_ID) from Interaction where (Protein1_ID="+protID+" or Protein2_ID="+protID+") and source=\"HPRD\"";
                String sqlProtIntCountOtherOPHID = "select count(distinct Protein1_ID, Protein2_ID) from Interaction where (Protein1_ID="+protID+" or Protein2_ID="+protID+") and source=\"OPHID\"";
                String sqlProtIntCountOtherALL = "select count(distinct Protein1_ID, Protein2_ID) from Interaction where Protein1_ID="+protID+" or Protein2_ID="+protID+";";
                String sqlProtSeq = "select AA_Sequence from Protein where ID="+protID;
                String sqlRefSeq = "select Accession from Other_Accession where Source=\"RefSeq\" and Protein_ID="+protID;
                String sqlhprd = "select Accession from Other_Accession where Source=\"HPRD\" and Protein_ID="+protID;
                String sqlSwissProt = "select Accession from Other_Accession where Source=\"SwissProt\" and Protein_ID="+protID;
                String sqlPreferredAccession = "select Accession from Other_Accession where Source=\"SwissProt\" and Protein_ID="+protID+" order by Accession limit 1";
                String sqlEntrezGene = "select Entrez_GeneID from GeneProteinUpdated where Protein_ID="+protID;
                
                String Accession = null;
                String preferredAccession = null;
                String Name = null;
                
                dbLinks = statement.executeQuery(sqlProtIPI);
                if (dbLinks.next()) { 
                    Accession = dbLinks.getString("Accession");
                    Name = dbLinks.getString("Name");
                }
                dbLinks = statement.executeQuery(sqlPreferredAccession);
                if (dbLinks.next()) {
                    preferredAccession = dbLinks.getString("Accession");
                }
                if (preferredAccession == null) {
                    preferredAccession = Accession;
                }
                
                //dbLinks = statement.executeQuery(sqlProtIntCount);
                //dbLinks.next();
                
                //Layout table
                int maxNodes = 30;
                out.println("<h3> Protein: "+Name+"</h3>");
                
                
                out.println("<h4>Protein Summary:</h4>");
                out.println("<p>Below is all the known data within the database for the " +
                "protein "+Name+"</p>" +
                "<p>Clicking on the database references takes you through to that entry.</p>" +
                "<p></p>");
                out.println("<TABLE border=\"1\" width=\"450\" class=\"table table-sm table-bordered pips-data-table\">");
                if (preferredAccession != null && Accession != null && preferredAccession.compareTo(Accession) != 0) {
                    out.println("<TR><TD width=\"100px\">Protein Name</TD><TD width=\"100px\">"+Name+"</TD><TD width=\"100px\">UniProt Reference</TD><TD width=\"100px\"><a href=http://www.uniprot.org/uniprot/"+preferredAccession+" title=\"Link to UniProt\">"+preferredAccession+"</a></TD></TR>");
                    out.println("<TR><TD width=\"100px\">Legacy IPI Reference</TD><TD colspan=\"3\"><a href=http://srs.ebi.ac.uk/srsbin/cgi-bin/wgetz?-e+[IPI-acc:"+Accession+"]+-vn+2 title=\"Link to IPI @ EBI\">"+Accession+"</a></TD></TR>");
                } else {
                    String referenceLabel = "Reference";
                    if (Accession != null && Accession.startsWith("IPI")) {
                        referenceLabel = "Legacy IPI Reference";
                    }
                    out.println("<TR><TD width=\"100px\">Protein Name</TD><TD width=\"100px\">"+Name+"</TD><TD width=\"100px\">"+referenceLabel+"</TD><TD width=\"100px\">"+Accession+"</TD></TR>");
                }
                dbLinks = statement.executeQuery(sqlProtDesc);
                while (dbLinks.next()) {
                    out.println("<TR><TD>Protein Description</TD><TD colspan=\"3\">"+dbLinks.getString(1)+"</TD></TR>");
                }
                dbLinks = statement.executeQuery(sqlProtIntCount);
                if (dbLinks.next()) {
                    out.println("<TR><TD colspan=\"3\">No. Interactions when score &ge; 2500</TD><TD><A href=html_form_action.jsp?Interactions="+Interactions+"&Prot="+preferredAccession+"&LR=2500&Modules_check="+modules+" title=\"View Interactions\">"+dbLinks.getString(7)+"</A></TD></TR>");
                    out.println("<TR><TD colspan=\"3\">No. Interactions when score &ge; 250</TD><TD><A href=html_form_action.jsp?Interactions="+Interactions+"&Prot="+preferredAccession+"&LR=250&Modules_check="+modules+" title=\"View Interactions\">"+dbLinks.getString(6)+"</A></TD></TR>");
                    out.println("<TR><TD colspan=\"3\">No. Interactions when score &ge; 25</TD><TD><A href=html_form_action.jsp?Interactions="+Interactions+"&Prot="+preferredAccession+"&LR=25&Modules_check="+modules+" title=\"View Interactions\">"+dbLinks.getString(5)+"</A></TD></TR>");
                    out.println("<TR><TD colspan=\"3\">No. Interactions when score &ge; 12.5</TD><TD><A href=html_form_action.jsp?Interactions="+Interactions+"&Prot="+preferredAccession+"&LR=12.5&Modules_check="+modules+" title=\"View Interactions\">"+dbLinks.getString(4)+"</A></TD></TR>");
                    out.println("<TR><TD colspan=\"3\">No. Interactions when score &ge; 2.5</TD><TD><A href=html_form_action.jsp?Interactions="+Interactions+"&Prot="+preferredAccession+"&LR=2.5&Modules_check="+modules+" title=\"View Interactions\">"+dbLinks.getString(3)+"</A></TD></TR>");
                    out.println("<TR><TD colspan=\"3\">No. Interactions when score &ge; 1</TD><TD><A href=html_form_action.jsp?Interactions="+Interactions+"&Prot="+preferredAccession+"&LR=1&Modules_check="+modules+" title=\"View Interactions\">"+dbLinks.getString(2)+"</A></TD></TR>");
                }
                
                out.println("<TR><TD colspan = \"4\">Interactions in other databases:</TD></TR>");
                dbLinks = statement.executeQuery(sqlProtIntCountOtherALL);
                if (dbLinks.next()) {
                    out.println("<TR><TD colspan=\"3\">No. of interactions in other databases</TD><TD><A href=OtherDBpred.jsp?Interactions="+Interactions+"&Prot="+protID+"&Modules_check="+modules+"&db=ALL title=\"View Interactions\">"+dbLinks.getString(1)+"</A></TD></TR>");
                }
                if (dbLinks.next()) {
                dbLinks = statement.executeQuery(sqlProtIntCountOtherBIND);
                }
                if (dbLinks.next()) {
                    out.println("<TR><TD colspan=\"3\">No. Interactions in BIND</TD><TD><A href=OtherDBpred.jsp?Interactions="+Interactions+"&Prot="+protID+"&Modules_check="+modules+"&db=BIND title=\"View Interactions\">"+dbLinks.getString(1)+"</A></TD></TR>");
                }
                dbLinks = statement.executeQuery(sqlProtIntCountOtherDIP);
                
                if (dbLinks.next()) {
                    out.println("<TR><TD colspan=\"3\">No. Interactions in DIP</TD><TD><A href=OtherDBpred.jsp?Interactions="+Interactions+"&Prot="+protID+"&Modules_check="+modules+"&db=DIP title=\"View Interactions\">"+dbLinks.getString(1)+"</A></TD></TR>");
                }
                dbLinks = statement.executeQuery(sqlProtIntCountOtherHPRD);
                
                if (dbLinks.next()) {
                    out.println("<TR><TD colspan=\"3\">No. Interactions in HPRD</TD><TD><A href=OtherDBpred.jsp?Interactions="+Interactions+"&Prot="+protID+"&Modules_check="+modules+"&db=HPRD title=\"View Interactions\">"+dbLinks.getString(1)+"</A></TD></TR>");
                }
                dbLinks = statement.executeQuery(sqlProtIntCountOtherOPHID);
                
                if (dbLinks.next()) {
                    out.println("<TR><TD colspan=\"3\">No. Interactions in OPHID</TD><TD><A href=OtherDBpred.jsp?Interactions="+Interactions+"&Prot="+protID+"&Modules_check="+modules+"&db=OPHID title=\"View Interactions\">"+dbLinks.getString(1)+"</A></TD></TR>");
                }
                out.println("<TR><TD colspan = \"4\">Other database reference links</TD></TR>");
                out.println("<TR><TD>RefSeq</TD><TD>HPRD Ref</TD><TD>UniProt Ref</TD><TD>Entrez Gene Ref</TD></TR>");
                out.print("<TR><TD>");
                
                //Execute queries and layout.
                dbLinks = statement.executeQuery(sqlRefSeq);
                while (dbLinks.next()) {
                    out.println("<a href=http://www.ncbi.nlm.nih.gov/entrez/query.fcgi?db=protein&cmd=search&term="+dbLinks.getString("Accession")+" title=\"Link to RefSeq\">"+dbLinks.getString("Accession") + "<br>");
                }
                out.println("</TD><TD>");
                dbLinks = statement.executeQuery(sqlhprd);
                while (dbLinks.next()) {
                    String HPRD_accn = dbLinks.getString("Accession");
                    String[] HPRD_id = HPRD_accn.split("_");
                    out.println("<a href=http://www.hprd.org/protein/"+HPRD_id[1]+" title=\"Link to HPRD\">"+dbLinks.getString("Accession") + "</a><br>");
                }
                out.println("</TD><TD>");
                dbLinks = statement.executeQuery(sqlSwissProt);
                while (dbLinks.next()) {
                    out.println("<a href=http://www.uniprot.org/entry/"+dbLinks.getString("Accession")+" title=\"Link to UniProt\">"+dbLinks.getString("Accession") + "</a><br>");
                }
                out.println("</TD><TD>");
                dbLinks = statement.executeQuery(sqlEntrezGene);
                while (dbLinks.next()) {
                    out.println("<a href=http://www.ncbi.nlm.nih.gov/entrez/query.fcgi?db=gene&cmd=Retrieve&dopt=full_report&list_uids="+dbLinks.getString("Entrez_GeneID")+" title=\"Link to Entrez\">"+dbLinks.getString("Entrez_GeneID") + "</a><br>");
                }
                out.println("</TD></TR><TR><TD colspan=\"4\"><code>");
                dbLinks = statement.executeQuery(sqlProtSeq);
                
                //Get the protein sequence and formate the layout.
                while (dbLinks.next()) {
                    String protSeq = dbLinks.getString("AA_sequence");
                    String newProtLine = "Sequence:<br>";
                    int whole10 = protSeq.length()/10;
                    int remainder = protSeq.length()%10;
                    
                    for (int i = 1; i<=whole10; i++) {
                        for (int j = 0; j<=9; j++) {
                            newProtLine = newProtLine + protSeq.charAt(((i-1)*10)+j);
                        }
                        newProtLine = newProtLine + " ";
                        if (i%5 == 0) {
                            out.println(newProtLine + "<br>");
                            newProtLine = "";
                        }
                    }
                    out.println(newProtLine.concat(protSeq.substring(protSeq.length()-remainder,protSeq.length())));
                }
                
                out.println("</code></TD></TR></TABLE><br>");
                
                out.println("<h4>View the Interaction Network:</h4>");
                out.println("<p>" +
                "To view a network of proteins that are predicted to interact with "+Name+" please select the " +
                "required minimum interaction score, the depth away from "+Name+" that you would like to search and if you " +
                "want to view the proteins that are predicted to interact with other listed proteins or not." +
                "</p>");
                out.println("<table class=\"table table-sm table-bordered pips-data-table\">" +
                "    <form name=param action=\"startGView.jsp\" method=\"get\">" +
                "        <input type=hidden name=protID value="+protID+">" +
                "        <tr><td>" +
                "        Minimum Score: </td><td><input type=text name=\"lrCutOff\" value=\"25\"></td></tr>");
                /*out.println("        Likelihood Ratio Cut Off: </td><td>" +
                        "<select name=\"lrCutOff\" size=\"7\">");
                if (dbLinks.getInt(2)>0) {
                    ArrayList cutOffPoints = new ArrayList();
                    for (int i=0; i<7; i++) {
                        if (dbLinks.getInt(i+1)<maxNodes) {
                            cutOffPoints.add(i);
                            out.println("            <option selected>400" +
                                    "            <option>1000" +
                                    "            <option>5000" +
                                    "            <option>10000" +
                                    "            <option>100000" +
                                    "            <option>1000000");
                        }
                    }
                }
                out.println("</td></tr>");*/
                out.println("        <tr><td>" +
                "        Depth: </td><td><select name=\"depth\" size=\"1\">" +
                "            <option selected>1" +
                "            <option>2" +
                "        </select>" +
                "        </td></tr>" +
                "        <tr><td>" +
                "        Include single interacting proteins:</td><td>" +
                "        Yes: <input type=\"radio\" name=\"children\" value=\"true\" checked>" +
                "        No: <input type=\"radio\" name=\"children\" value=\"false\">" +
                "        </td></tr><tr><td>");
                
                dbLinks = statement.executeQuery(sqlProtIntCount);
                if (dbLinks.next()) {
                    if (dbLinks.getInt(2)>0) {
                        out.println("        <input type=submit value=\"Create Network ...\">");
                    } else {
                        out.println("        <input type=submit value=\"Create Network ...\" disabled>");
                    }
                } else {
                    out.println("        <input type=submit value=\"Create Network ...\" disabled>");
                }
                
                
                out.println("    </form>" +
                "    </td></tr>" +
                "    </table>" +
                "    <p>" +
                "        The viewer uses Java Web Start to launch and requires Java 1.5 or greater to run. " +
                "        When loading you will need to click click \"Run\" when presented " +
                "        with a security warning." +
                "    </p>" +
                "    <p>" +
                "        While loading a splash screen will be displayed, clicking on the image will " +
                "        remove it, but the application will carry on loading in the background." +
                "    </p>" +
                "    <p>" +
                "        For more information please view the <a href=\"HelpDoc.jsp#pnv\" title=\"Help Document\">help documentation</a>." +
                "    </p>");
                out.println("<br>");
                
                //Close the db connection
                statement.close();
                connection.close();
            } catch (SQLException msg) {
                out.println("SQL error 1:<p>"+msg.getMessage()+"</p>");
            }
            %>
            <br>
        </div>
        
        <jsp:include page="googleAnalytics.txt" />
    </body>
</html>
