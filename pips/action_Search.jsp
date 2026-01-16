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

<jsp:useBean id="protS" scope="session" class="PIPs.ProtSeqbean" />
<jsp:setProperty name="protS" property="*" />
<jsp:useBean id="pip" scope="session" class="PIPs.PIPbean" />
        
        <%
        //Check the JDBC modules exist
        try {
            Class.forName("com.mysql.jdbc.Driver");
        } catch(ClassNotFoundException msg) {
            out.println("Error loading driver: " + msg.getMessage());
        }
        
        if (protS.getTitle()==null) {
            out.println("<!DOCTYPE HTML PUBLIC \"-//W3C//DTD HTML 4.01//EN\">" +
            "<html><head>" +
            "<meta http-equiv=\"Content-Type\" content=\"text/html; charset=UTF-8\">" +
            "<META HTTP-EQUIV=\"Refresh\" CONTENT=\"0; URL=search.jsp?t="+protS.getTitle()+"&s="+protS.getProtSeq()+"\">" +
            "<title>Predicted human protein-protein interaction browser</title>" +
            "<LINK REL=stylesheet HREF=\"style.css\" TYPE=\"text/css\">" +
            "</head>" +
            "<body>");
        } else if (protS.getProtSeq()==null) {
            out.println("<!DOCTYPE HTML PUBLIC \"-//W3C//DTD HTML 4.01//EN\">" +
            "<html><head>" +
            "<meta http-equiv=\"Content-Type\" content=\"text/html; charset=UTF-8\">" +
            "<META HTTP-EQUIV=\"Refresh\" CONTENT=\"0; URL=search.jsp?t="+protS.getTitle()+"&s="+protS.getProtSeq()+"\">" +
            "<title>Predicted human protein-protein interaction browser</title>" +
            "<LINK REL=stylesheet HREF=\"style.css\" TYPE=\"text/css\">" +
            "</head>" +
            "<body>");
        } else {
            pip.setTitle(protS.getTitle());
            pip.setProtSeq(protS.getProtSeq());
            pip.setSearchType(protS.getSearchType());

            long df = System.currentTimeMillis();
            String tag = String.valueOf(df);
            tag = tag.substring(4, 12);
            tag = "P" + tag;
            session.setAttribute("tag", tag);
            //out.print(tag+"<br>");

            session.setAttribute("usrProt", pip.getProtSeq());
            session.setAttribute("usrTitle", pip.getTitle());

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
            log.println(date + "\t" + ipAddressString + "\taction_search.jsp\t" + tag);
            log.close();
            
            //Create connection
            try {
                Connection connection = DriverManager.getConnection("jdbc:mysql://" + System.getenv("DB_HOST") + ":" + System.getenv("DB_PORT") + "/" + System.getenv("DB_NAME") + "?allowPublicKeyRetrieval=true&useSSL=false", System.getenv("DB_USER"), System.getenv("DB_PASSWORD"));
                Statement statement = connection.createStatement();

                /*
                * This code was used before the creation of a PIPbean method to perform
                * the MD5 search using MagicMatch.
                *
                String sqlQuery = "select ID from Protein where MD5(AA_sequence)=MD5(\""+pip.getProtSeq()+"\")";
                //out.println(sqlQuery);

                ResultSet rs = statement.executeQuery(sqlQuery);
                rs.next();
                String protID = rs.getString("ID");
                rs.close();
                */

                //out.println("<br>"+pip.getProtSeq());
                //out.println("<br>"+pip.getTitle());

                // Get paths from environment variables
                String magicmatchBin = System.getenv("MAGICMATCH_BIN");
                if (magicmatchBin == null) magicmatchBin = "/opt/pips/bin/magicmatch";
                String magicmatchDB = System.getenv("MAGICMATCH_DB");
                if (magicmatchDB == null) magicmatchDB = "/opt/pips/database/MD5sequences.fasta";
                String tmpDir = System.getenv("MAGICMATCH_TMP");
                if (tmpDir == null) tmpDir = "/opt/pips/tmp";

                //Using the MagicMatch method
                //String protID = pip.md5Search(pip.getProtSeq(), pip.getTitle());
                String protID = null;
                String md5String = "";

                try {
                    MessageDigest md = MessageDigest.getInstance("MD5");
                    md.reset();
                    md.update(pip.getProtSeq().getBytes());
                    byte[] md5 = md.digest();
                    md5String = pip.dumpBytes(md5);
                    //out.println("<br>MD5 Digest: " + md5String);

                } catch (NoSuchAlgorithmException nsae) {
                    //out.println("system error" + nsae);
                }


                // Stream to write file
                FileOutputStream fout;

                try {
                    // Open an output stream
                    fout = new FileOutputStream(tmpDir + "/MD5" + tag + ".fasta");

                    // Print a line of text
                    new PrintStream(fout).println(md5String + "\t" + pip.getTitle());

                    // Close our output stream
                    fout.close();
                }
                // Catches any error conditions
                catch (IOException e) {
                    //System.err.println("Unable to write to file");
                    //System.exit(-1);
                }

                String line = null;
                try {
                    Runtime r = Runtime.getRuntime();
                    String job_sub_string;
                    job_sub_string = magicmatchBin + " -fe " + magicmatchDB + " " + tmpDir + "/MD5" + tag + ".fasta -c";
                    //out.println("<br>"+job_sub_string);
                    Process p = r.exec(job_sub_string);
                    BufferedReader input = new BufferedReader(new InputStreamReader(p.getInputStream()));
                    String [] temp = null;
                    while ((line = input.readLine()) != null) {
                        temp = line.split("\\s");
                        //out.println("Predicted protID: "+temp[1]);
                        protID = temp[1];
                    }
                    input.close();
                    int exitVal = p.waitFor();
                    //out.println("Exited with error code: " + exitVal);

                } catch (Exception e) {
                    out.println("<BR>MagicMatch Error: "+e.toString());
                }


                //out.println("<br>protID: "+protID+"<br>");

                if (protID != null) {
                    out.println("<!DOCTYPE HTML PUBLIC \"-//W3C//DTD HTML 4.01//EN\">" +
                                "<html><head>" +
                                "<meta http-equiv=\"Content-Type\" content=\"text/html; charset=UTF-8\">" +
                                "<META HTTP-EQUIV=\"Refresh\" CONTENT=\"0; URL=Identifier.jsp?ID="+protID+"&Interactions=Prot&LR=400&modules=off>" +
                                "<title>Predicted human protein-protein interaction browser</title>" +
                                "<LINK REL=stylesheet HREF=\"style.css\" TYPE=\"text/css\">" +
                                "</head>");
                    /*out.println(pip.getTitle()+" has been found within the PIP<br>");
                    out.println("<p>The following data has been found that corresponds to your protein</p>");
                    out.println("<p>Click on the Protein name in the table to view all proteins that interact with "+protS.getTitle()+"</p>");

                    //Set up query
                    ResultSet dbLinks;

                    //SQL strings
                    String sqlProtIPI = "select Name, Accession from Protein where ID="+protID;
                    String sqlProtSeq = "select AA_Sequence from Protein where ID="+protID;
                    String sqlRefSeq = "select Accession from Other_Accession where Source=\"RefSeq\" and Protein_ID="+protID;
                    String sqlhprd = "select Accession from Other_Accession where Source=\"HPRD\" and Protein_ID="+protID;
                    String sqlSwissProt = "select Accession from Other_Accession where Source=\"SwissProt\" and Protein_ID="+protID;
                    String sqlEntrezGene = "select Entrez_GeneID from GeneProteinUpdated where Protein_ID="+protID;

                    //Layout table
                    out.println("<h3> Protein Summary:</h3>");
                    //out.println("SQL Query: "+sqlRefSeq+";");
                    out.println("<TABLE border=\"1\" width=\"400\">");
                    dbLinks = statement.executeQuery(sqlProtIPI);
                    dbLinks.next();
                    out.println("<TR><TD width=\"100px\">Protein Name</TD><TD width=\"100px\"><A href=html_form_action.jsp?Interactions=Prot&Prot="+dbLinks.getString("Accession")+"&LR_check=\"on\"&LR=400>"+dbLinks.getString("Name")+"</TD><TD width=\"100px\">IPI Reference</TD><TD width=\"100px\"><a href=http://srs.ebi.ac.uk/srsbin/cgi-bin/wgetz?-e+[IPI-acc:"+dbLinks.getString("Accession")+"]+-vn+2>"+dbLinks.getString("Accession")+"</a></TD></TR>");
                    out.println("<TR><TD colspan=\"4\"></TD></TR>");
                    out.println("<TR><TD colspan = \"4\">Other database reference links</TD></TR>");
                    out.println("<TR><TD>RefSeq</TD><TD>HPRD Ref</TD><TD>Swiss Prot Ref</TD><TD>Entrez Gene Ref</TD></TR>");
                    out.print("<TR><TD>");

                    //Execute queries and layout.
                    dbLinks = statement.executeQuery(sqlRefSeq);
                    while (dbLinks.next()) {
                        out.println("<a href=http://www.ncbi.nlm.nih.gov/entrez/query.fcgi?db=protein&cmd=search&term="+dbLinks.getString("Accession")+">"+dbLinks.getString("Accession") + "<br>");
                    }
                    out.println("</TD><TD>");
                    dbLinks = statement.executeQuery(sqlhprd);
                    while (dbLinks.next()) {
                        out.println("<a href=http://www.ncbi.nlm.nih.gov/entrez/query.fcgi?db=protein&cmd=search&term="+dbLinks.getString("Accession")+">"+dbLinks.getString("Accession") + "</a><br>");
                    }
                    out.println("</TD><TD>");
                    dbLinks = statement.executeQuery(sqlSwissProt);
                    while (dbLinks.next()) {
                        out.println("<a href=http://www.uniprot.org/entry/"+dbLinks.getString("Accession")+">"+dbLinks.getString("Accession") + "</a><br>");
                    }
                    out.println("</TD><TD>");
                    dbLinks = statement.executeQuery(sqlEntrezGene);
                    while (dbLinks.next()) {
                        out.println("<a href=http://www.ncbi.nlm.nih.gov/entrez/query.fcgi?db=gene&cmd=Retrieve&dopt=full_report&list_uids="+dbLinks.getString("Entrez_GeneID")+">"+dbLinks.getString("Entrez_GeneID") + "</a><br>");
                    }
                    out.println("</TD></TR><TR><TD colspan=\"4\"><code>");
                    dbLinks = statement.executeQuery(sqlProtSeq);

                    //Get the protein sequence and formate the layout.
                    while (dbLinks.next()) {
                        String protSeq = dbLinks.getString("AA_sequence");
                        String newProtLine = "";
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
                    dbLinks.close();
                    out.println("</code></TD></TR></TABLE><br>");*/
                } else {
                    out.println("<!DOCTYPE HTML PUBLIC \"-//W3C//DTD HTML 4.01//EN\">" +
                                "<html><head>" +
                                "<meta http-equiv=\"Content-Type\" content=\"text/html; charset=UTF-8\">" +
                                "<title>Predicted human protein-protein interaction browser</title>" +
                                "<LINK REL=stylesheet HREF=\"style.css\" TYPE=\"text/css\"></head>" +
                                "<div class=\"headerImage\">" +
                                "<a href=\"http://www.dundee.ac.uk\"><img src=\"images/logo_clear_small.png\" border=\"0\"></a>" +
                                "</div>" +
                                "<div class=\"headerTitle\">" +
                                "<a href=\"index.jsp\"><img src=\"images/pips-title.png\" border=\"0\"></a>" +
                                "</div>" +
                                "<div class=\"menuCol\">" +
                                "<TABLE width=\"100%\">" +
                                    "<TR>" +
                                    "<TD><A href=\"index.jsp\">Home</A></TD>" +
                                    "</TR>" +
                                    "<TR>" +
                                    "<TD><A href=\"search.jsp\">Advanced Search</A></TD>" +
                                    "</TR>" +
                                    "<TR>" +
                                    "<TD><A href=\"HelpDoc.jsp\">Help</A></TD>" +
                                    "</TR>" +
                                    "<TR>" +
                                    "<TD><A href=\"updates.jsp\">Update History</A></TD>" +
                                    "</TR>" +
                                    "<TR>" +
                                    "<TD><A href=\"dbStats.jsp\">Statistics</A></TD>" +
                                    "</TR>" +
                                    "<TR>" +
                                    "<TD><A href=\"dbStats.jsp\">Downloads</A></TD>" +
                                    "</TR>" +
                                    "<TR>" +
                                    "<TD><A href=\"http://www.compbio.dundee.ac.uk\">The Barton Group</A></TD>" +
                                    "</TR>" +
                                    "</TABLE>" +
                                    "</div>" +
                                    "<div class=\"mainPage\">");
                    out.println("<p>Your protein does not exist within the database.</p>");
                    out.println("<p>Would you like to submit your sequence to a Blast search that might be able to find the nearest human homologue of your protein?</p>");
                    out.println("<TABLE><TD><TR>");
                    out.println("<form method=\"POST\" action=\"blast_search.jsp?tag="+tag+"\">");
                    out.println("<input type=\"hidden\" name=\"title\" value=\""+pip.getTitle()+"\">");
                    out.println("<input type=\"hidden\" name=\"protseq\" value=\""+pip.getProtSeq()+"\">");
                    out.println("<input type=\"submit\" value=\"Blast\"></form>");
                    out.println("</TR><TR>");
                    out.println("<form method=\"POST\" action=\"search.jsp\">");
                    out.println("<input type=\"submit\" value=\"Cancel\"></form>");
                    out.println("</TR></TD></TABLE>");
                }

                //Close the db connection
                statement.close();
                connection.close();

            } catch (SQLException msg) {
                out.println("SQL error 1:<p>"+msg.getMessage()+"</p>");
            }
        }
        
        %>
        <br>
        </table>
    </div>
    <jsp:include page="googleAnalytics.txt" />
    </body>
</html>
