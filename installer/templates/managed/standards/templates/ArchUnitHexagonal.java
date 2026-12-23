package architecture;

import com.tngtech.archunit.core.domain.JavaClasses;
import com.tngtech.archunit.core.importer.ClassFileImporter;
import com.tngtech.archunit.lang.ArchRule;
import org.junit.jupiter.api.Test;

import static com.tngtech.archunit.lang.syntax.ArchRuleDefinition.noClasses;

/**
 * 把 domain 包名改成服务仓里的真实包。
 * 领域不得依赖 Web、ORM 和适配器实现。
 */
class HexagonalRulesTest {

    private final JavaClasses classes = new ClassFileImporter().importPackages("com.example");

    @Test
    void domain_does_not_depend_on_frameworks_or_adapters() {
        ArchRule rule = noClasses()
                .that().resideInAPackage("..domain..")
                .should().dependOnClassesThat().resideInAnyPackage(
                        "..adapter..",
                        "..infrastructure..",
                        "org.springframework..",
                        "jakarta.persistence.."
                );
        rule.check(classes);
    }
}
