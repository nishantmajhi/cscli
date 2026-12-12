/* Course: CSC409 Advanced Java Programming
 * Unit 5: Java Mail API - receiving email with IMAP (Store, Folder, Message)
 * Connects to a mailbox over IMAPS (port 993), opens INBOX read-only and lists the
 * sender, subject and date of the newest messages, printing the text of the latest one.
 * Needs javax.mail-1.6.2.jar + activation-1.1.jar. Set IMAP_HOST (e.g. imap.gmail.com), MAIL_USER, MAIL_PASS.
 * Run: java -cp "javax.mail-1.6.2.jar;activation-1.1.jar" aj_java_mail_receive.java [count]   (default 5)
 * For POP3 use the protocol "pop3s" and port 995 instead.
 */
import java.io.IOException;
import java.util.Properties;
import javax.mail.*;
import javax.mail.internet.MimeMultipart;

class aj_java_mail_receive {
    // Extract plain text from a message that may be multipart
    static String textOf(Part p) throws MessagingException, IOException {
        if (p.isMimeType("text/plain")) {
            return (String) p.getContent();
        }
        if (p.isMimeType("multipart/*")) {
            MimeMultipart mp = (MimeMultipart) p.getContent();
            for (int i = 0; i < mp.getCount(); i++) {
                String t = textOf(mp.getBodyPart(i));
                if (t != null) {
                    return t;
                }
            }
        }
        return null;
    }

    public static void main(String[] args) throws MessagingException, IOException {
        String host = System.getenv("IMAP_HOST");
        String user = System.getenv("MAIL_USER");
        String pass = System.getenv("MAIL_PASS");
        int count = args.length > 0 ? Integer.parseInt(args[0]) : 5;
        if (host == null || user == null || pass == null) {
            System.out.println("Set IMAP_HOST, MAIL_USER and MAIL_PASS to read a real mailbox.");
            return;
        }

        Properties props = new Properties();
        props.put("mail.store.protocol", "imaps");
        props.put("mail.imaps.port", "993");
        Session session = Session.getInstance(props);

        Store store = session.getStore("imaps");
        store.connect(host, user, pass);
        Folder inbox = store.getFolder("INBOX");
        inbox.open(Folder.READ_ONLY);
        int total = inbox.getMessageCount();
        System.out.println("INBOX has " + total + " messages (" + inbox.getUnreadMessageCount() + " unread)");

        int start = Math.max(1, total - count + 1);           // message numbers start at 1
        Message[] messages = inbox.getMessages(start, total);
        for (int i = messages.length - 1; i >= 0; i--) {
            Message m = messages[i];
            Address[] from = m.getFrom();
            System.out.println("#" + m.getMessageNumber() + "  " + m.getSentDate()
                    + "  from " + (from != null && from.length > 0 ? from[0] : "?")
                    + "  subject: " + m.getSubject());
        }
        if (messages.length > 0) {
            String text = textOf(messages[messages.length - 1]);
            System.out.println("\nText of the newest message:\n"
                    + (text == null ? "(no plain text part)" : text.substring(0, Math.min(500, text.length()))));
        }
        inbox.close(false);
        store.close();
    }
}
