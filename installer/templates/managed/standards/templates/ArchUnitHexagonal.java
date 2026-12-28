package architecture;

import com.tngtech.archunit.core.domain.JavaClasses;
import com.tngtech.archunit.core.importer.ClassFileImporter;
import com.tngtech.archunit.lang.ArchRule;
import org.junit.jupiter.api.Test;

import static com.tngtech.archunit.lang.syntax.ArchRuleDefinition.noClasses;

/**
 * 把包名改成服务仓里的真实包结构（如 com.yourorg.yourapp）。
 * 锁住六边形与 CQRS 依赖方向：
 * 1. 领域层不依赖 Web、ORM、Spring 与适配器实现；
 * 2. 入站适配器不绕过应用层直接依赖出站适配器或持久化实现；
 * 3. 应用层查询路径不调用领域写仓储端口。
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
                        "..application..",
                        "org.springframework..",
                        "jakarta.persistence..",
                        "jakarta.servlet..",
                        "javax.persistence.."
                );
        rule.check(classes);
    }

    @Test
    void inbound_adapters_do_not_bypass_application_to_access_outbound_or_persistence() {
        ArchRule rule = noClasses()
                .that().resideInAnyPackage("..adapter.in..", "..controller..")
                .should().dependOnClassesThat().resideInAnyPackage(
                        "..adapter.out..",
                        "..infrastructure.persistence..",
                        "jakarta.persistence..",
                        "javax.persistence.."
                )
                .allowEmptyShould(true);
        rule.check(classes);
    }

    @Test
    void query_services_do_not_depend_on_write_repositories() {
        ArchRule rule = noClasses()
                .that().resideInAPackage("..application.query..")
                .should().dependOnClassesThat().resideInAPackage("..domain..repository..")
                .allowEmptyShould(true);
        rule.check(classes);
    }
}
