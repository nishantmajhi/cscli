/* Course: CSC409 Advanced Java Programming
 * Unit 5: Java Mail API - sending email with SMTP (Session, MimeMessage, Transport)
 * Builds a multipart message (text + attachment). With SMTP settings in environment
 * variables it really sends it (STARTTLS, port 587); otherwise it prints the raw message.
 * Needs javax.mail-1.6.2.jar and, on Java 11+, activation-1.1.jar (Jakarta Mail 2.x uses jakarta.mail.*).
 * Run: java -cp "javax.mail-1.6.2.jar;activation-1.1.jar" aj_java_mail_send.java   (dry run; use : not ; on Linux/macOS)
 * Real send: set SMTP_HOST, SMTP_USER, SMTP_PASS (e.g. an app password) and MAIL_TO first.
 */
import java.io.IOException;
import java.util.Date;
import java.util.Properties;
import javax.mail.*;
import javax.mail.internet.*;

class aj_java_mail_send {
    public static void main(String[] args) throws MessagingException, IOException {
        String host = System.getenv("SMTP_HOST");             // e.g. smtp.gmail.com
        String user = System.getenv("SMTP_USER");
        String pass = System.getenv("SMTP_PASS");
        String to = System.getenv().getOrDefault("MAIL_TO", "student@example.com");
        String from = user != null ? user : "teacher@example.com";

        Properties props = new Properties();
        props.put("mail.smtp.host", host != null ? host : "localhost");
        props.put("mail.smtp.port", "587");
        props.put("mail.smtp.auth", "true");
        props.put("mail.smtp.starttls.enable", "true");       // upgrade the connection to TLS

        // The Authenticator supplies the user name and password when the server asks
        Session session = Session.getInstance(props, new Authenticator() {
            @Override
            protected PasswordAuthentication getPasswordAuthentication() {
                return new PasswordAuthentication(user, pass);
            }
        });

        MimeMessage message = new MimeMessage(session);
        message.setFrom(new InternetAddress(from, "CSC409 Lab"));
        message.setRecipients(Message.RecipientType.TO, InternetAddress.parse(to));
        message.setSubject("Lab 5: Java Mail API");
        message.setSentDate(new Date());

        // Multipart body: a text part and an attachment part
        MimeBodyPart text = new MimeBodyPart();
        text.setText("Hello,\n\nThis message was sent with the JavaMail API.\n", "UTF-8");
        MimeBodyPart attachment = new MimeBodyPart();
        attachment.setText("roll,name\n1,Asha\n2,Bikash\n", "UTF-8");
        attachment.setFileName("students.csv");
        Multipart body = new MimeMultipart();
        body.addBodyPart(text);
        body.addBodyPart(attachment);
        message.setContent(body);
        message.saveChanges();

        if (host == null || user == null || pass == null) {
            System.out.println("SMTP_HOST/SMTP_USER/SMTP_PASS not set: dry run, the message would be:\n");
            message.writeTo(System.out);                     // RFC 822 text of the message
            System.out.println();
        } else {
            Transport.send(message);                         // connect, authenticate, send
            System.out.println("Mail sent to " + to);
        }
    }
}
