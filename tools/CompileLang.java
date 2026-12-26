import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

import fr.emu129.infrastructure.lang.LangSource;

/**
 * Compile les textes du serveur (lang/text) comme il les sert au client : voir check-flash-client.sh.
 *
 * <pre>
 * javac -d classes emu129/emu-infrastructure/src/main/java/fr/emu129/infrastructure/lang/LangSource.java \
 *     emu129/emu-infrastructure/src/main/java/fr/emu129/infrastructure/lang/script/*.java
 * java -cp classes tools/CompileLang.java emu129/lang texts/lang
 * </pre>
 */
public class CompileLang {

    private static final Pattern ENTRY = Pattern.compile("([A-Za-z]+),fr,\\d+");
    private static final int VERSION = 1;

    public static void main(String[] arguments) throws IOException {
        Path source = Path.of(arguments[0]);
        Path output = Path.of(arguments[1]);
        Files.createDirectories(output.resolve("swf"));
        StringBuilder versions = new StringBuilder("&f=");
        Matcher entry = ENTRY.matcher(Files.readString(source.resolve("versions_fr.txt"), StandardCharsets.ISO_8859_1));
        while (entry.find()) {
            String name = entry.group(1);
            Path text = source.resolve("text").resolve(name + "_fr.txt");
            if (Files.isRegularFile(text)) {
                Files.write(output.resolve("swf").resolve(name + "_fr_" + VERSION + ".swf"),
                        LangSource.compile(Files.readString(text), VERSION));
                versions.append(name).append(",fr,").append(VERSION).append('|');
            }
        }
        Files.writeString(output.resolve("versions_fr.txt"), versions);
    }
}
