/* Course: CSC409 Advanced Java Programming
 * Unit 2: Java Applets and the applet life cycle: init(), start(), paint(), stop(), destroy().
 * Browsers no longer run applets and java.applet is deprecated for removal (JDK 8-25 only),
 * so main() hosts the applet in a Frame and calls the life-cycle methods as a browser did.
 * Build: javac aj_applet_life_cycle.java   Run: java aj_applet_life_cycle   (opens a window)
 * Old HTML: <applet code="aj_applet_life_cycle.class" width="420" height="120"></applet>
 */
import java.applet.Applet;
import java.awt.Color;
import java.awt.Frame;
import java.awt.Graphics;
import java.awt.event.WindowAdapter;
import java.awt.event.WindowEvent;

@SuppressWarnings("removal")
public class aj_applet_life_cycle extends Applet {
    private static final long serialVersionUID = 1L;
    private final StringBuilder log = new StringBuilder();

    private void record(String step) {
        log.append(step).append(' ');
        System.out.println("life cycle: " + step);
    }

    @Override public void init()    { record("init"); setBackground(Color.WHITE); }  // once, when loaded
    @Override public void start()   { record("start"); }    // each time the page is shown
    @Override public void stop()    { record("stop"); }     // each time the page is left
    @Override public void destroy() { record("destroy"); }  // once, when unloaded

    @Override
    public void paint(Graphics g) {                          // whenever it must be redrawn
        g.setColor(Color.BLUE);
        g.drawString("Hello from an applet!", 20, 40);
        g.drawRect(10, 20, 200, 30);
        g.drawString("Calls so far: " + log, 20, 80);
    }

    public static void main(String[] args) {
        aj_applet_life_cycle applet = new aj_applet_life_cycle();
        Frame frame = new Frame("Applet viewer (simulated)");
        frame.add(applet);
        frame.setSize(420, 140);
        applet.init();
        applet.start();
        frame.setVisible(true);
        frame.addWindowListener(new WindowAdapter() {
            @Override
            public void windowClosing(WindowEvent e) {
                applet.stop();
                applet.destroy();
                frame.dispose();
            }
        });
    }
}
