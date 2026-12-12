/* Course: CSC409 Advanced Java Programming
 * Unit 6: JavaFX Layouts - FlowPane, BorderPane, HBox, VBox and GridPane in one window:
 * BorderPane is the outer layout; its regions hold an HBox (top), a VBox (left), a
 * GridPane (center), and a FlowPane (bottom) that wraps when the window is narrowed.
 * Run: java --module-path <javafx-sdk>/lib --add-modules javafx.controls aj_javafx_layouts.java
 */
import javafx.application.Application;
import javafx.geometry.Insets;
import javafx.scene.Scene;
import javafx.scene.control.Button;
import javafx.scene.control.Label;
import javafx.scene.control.TextField;
import javafx.scene.layout.BorderPane;
import javafx.scene.layout.FlowPane;
import javafx.scene.layout.GridPane;
import javafx.scene.layout.HBox;
import javafx.scene.layout.VBox;
import javafx.stage.Stage;

public class aj_javafx_layouts extends Application {
    @Override
    public void start(Stage stage) {
        // HBox: children in one row
        HBox top = new HBox(10, new Button("Home"), new Button("Courses"), new Button("Contact"));
        top.setPadding(new Insets(10));
        top.setStyle("-fx-background-color: #dde6f0;");

        // VBox: children in one column
        VBox left = new VBox(8, new Label("Semester"), new Button("V"), new Button("VII"), new Button("VIII"));
        left.setPadding(new Insets(10));

        // GridPane: rows and columns, like a table (column, row)
        GridPane grid = new GridPane();
        grid.setHgap(10);
        grid.setVgap(10);
        grid.setPadding(new Insets(10));
        grid.add(new Label("Name:"), 0, 0);
        grid.add(new TextField(), 1, 0);
        grid.add(new Label("Email:"), 0, 1);
        grid.add(new TextField(), 1, 1);
        Button submit = new Button("Submit");
        grid.add(submit, 1, 2);

        // FlowPane: wraps children to the next line when out of space
        FlowPane bottom = new FlowPane(8, 8);
        bottom.setPadding(new Insets(10));
        for (String tag : new String[] {"Java", "JDBC", "Sockets", "JavaFX", "Servlets", "JSP", "RMI", "CORBA"}) {
            bottom.getChildren().add(new Button(tag));
        }

        // BorderPane: top, left, center, right, bottom regions
        BorderPane root = new BorderPane();
        root.setTop(top);
        root.setLeft(left);
        root.setCenter(grid);
        root.setBottom(bottom);
        root.setRight(new Label(" right "));

        stage.setScene(new Scene(root, 520, 330));
        stage.setTitle("JavaFX Layouts");
        stage.show();
    }

    public static void main(String[] args) {
        launch(args);
    }
}
