/* Course: CSC409 Advanced Java Programming
 * Unit 6: GUI with JavaFX - introduction: Application, Stage, Scene and scene graph,
 * the life cycle init() -> start() -> stop(), and an event handler on a Button.
 * JavaFX is not part of the JDK since Java 11: download the JavaFX SDK (openjfx.io).
 * Run: java --module-path <javafx-sdk>/lib --add-modules javafx.controls aj_javafx_hello.java
 */
import javafx.application.Application;
import javafx.geometry.Pos;
import javafx.scene.Scene;
import javafx.scene.control.Button;
import javafx.scene.control.Label;
import javafx.scene.layout.VBox;
import javafx.stage.Stage;

public class aj_javafx_hello extends Application {    // public: JavaFX creates it by reflection
    private int clicks = 0;

    @Override
    public void init() {
        System.out.println("init(): called before the window exists (no GUI work here)");
    }

    @Override
    public void start(Stage stage) {                   // Stage = window, Scene = its contents
        System.out.println("start(): build the scene graph on the JavaFX Application Thread");
        Label label = new Label("Hello, JavaFX!");
        Button button = new Button("Click me");
        button.setOnAction(e -> label.setText("Clicked " + (++clicks) + " time(s)"));

        VBox root = new VBox(15, label, button);       // root node of the scene graph
        root.setAlignment(Pos.CENTER);
        stage.setScene(new Scene(root, 300, 150));
        stage.setTitle("JavaFX Hello");
        stage.show();
    }

    @Override
    public void stop() {
        System.out.println("stop(): the window was closed after " + clicks + " clicks");
    }

    public static void main(String[] args) {
        launch(args);                                  // calls init(), start(), and later stop()
    }
}
