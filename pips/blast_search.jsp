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

   
   <div class="mainPage">
        <%
        pip.setTitle(protS.getTitle());
        pip.setProtSeq(protS.getProtSeq());
        pip.setSearchType(request.getParameter("tag"));
        
        String tag = pip.getSearchType();
        String title = pip.getTitle();
        String seq = pip.getProtSeq();
        
        //out.println("Tag: " + tag);
        //out.println("\tTitle: "+title);
        //out.println("<br>Sequence: "+seq);
        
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
        log.println(date + "\t" + ipAddressString + "\tblast_search.jsp\t" + tag);
        log.close();
        
        // Get paths from environment variables
        String queryDir = System.getenv("BLAST_QUERY_DIR");
        if (queryDir == null) queryDir = "/opt/pips/query";
        String blastScript = System.getenv("BLAST_SCRIPT_PATH");
        if (blastScript == null) blastScript = "/opt/pips/bin/Blast_OO.pl";
        String blastDB = System.getenv("BLAST_DB_PATH");
        if (blastDB == null) blastDB = "/opt/pips/database/prot_human";
        String workDir = System.getenv("BLAST_WORK_DIR");
        if (workDir == null) workDir = "/opt/pips/tmp";
        
        // Create Fasta file from sequence.
        FileOutputStream fout;
        try {
            fout = new FileOutputStream(queryDir + "/" + tag + ".fasta");
            // Print out the title line and sequence
            new PrintStream(fout).println(">" + tag + "|" + title + "\n" + seq);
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
            job_sub_string = blastScript + " " + queryDir + "/" + tag + ".fasta " + queryDir + "/ " + tag + " " + workDir + "/ " + blastDB + " " + workDir + "/";
            //out.println("<br>Job String: "+job_sub_string);
            Process p = r.exec(job_sub_string);
            BufferedReader input = new BufferedReader(new InputStreamReader(p.getInputStream()));
            String [] temp = null;
            while ((line = input.readLine()) != null) {
                //temp = line.split("\\s");
                //out.println("<br>Job String: "+line);
            }
            input.close();
            
            /* This returns the status of the program when it was run
             * Exit Val     Meaning
             *    0         All ran as it should do
             *    1
             *    2         File Not Found
             */
            int exitVal = p.waitFor();
            //out.println("<br>Exited with error code: " + exitVal);
            
            if (exitVal==0) {
                out.println("<p>Your sequence has been submitted successfully</p>");
                out.println("Your reference for this query is: " + tag);
                out.println("<p>To find out if your results are ready for collection, " +
                "please click on the Retrieve Results button below.</p>");
                out.println("<form name=\"input\" action=\"blast_retrieve.jsp\" method=\"get\">");
                out.println("<input type=\"hidden\" name=\"tag\" value=\""+tag+"\">");
                out.println("<input type=\"submit\" value=\"Retrieve Results\">");
                out.println("</form>");
                out.println("<p>Please make a note of your query reference number " +
                "as if your sequence has not been processed, then you can query its " +
                "status by going back to the <A href=\"search.jsp\">Search</A> page.</p>");
            }
            
            
        } catch (Throwable t) {
            System.out.println("Resultant Error: ");
            t.printStackTrace();
        }
        
        
        
        %>
        <br>
   <div>
       <jsp:include page="googleAnalytics.txt" />
       </body>
</html>
