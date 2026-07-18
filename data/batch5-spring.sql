USE interview_question_bank;

-- ============================
-- BATCH 5: Spring 框架 (10题)
-- ============================

-- 1. Spring IOC
INSERT INTO t_problem (title, description, difficulty, weight, status, author_id) VALUES
('Spring IOC 容器与依赖注入原理', '# Spring IOC\n\n## 核心考点\n1. IOC（控制反转）：把对象创建交给容器，通过 DI 注入依赖\n2. BeanFactory vs ApplicationContext\n3. 三种注入方式：构造器注入、Setter 注入、字段注入（@Autowired）\n4. Bean 的作用域：singleton / prototype / request / session\n5. 循环依赖：三级缓存解决 singleton 的 setter 注入循环依赖\n\n## 期望回答时长\n6-8 分钟', 'Medium', 5, 'published', 1);

SET @p_id = LAST_INSERT_ID();
INSERT INTO t_problem_tag (problem_id, tag_id) VALUES (@p_id, (SELECT id FROM t_tag WHERE name='Spring IOC'));

INSERT INTO t_solution (problem_id, title, content, language, time_complexity, space_complexity, approach, sort_order) VALUES
(@p_id, '标准解答', '# Spring IOC\n\n## 1. IOC vs DI\n\nIOC 是思想（控制反转），DI 是实现（依赖注入）。Spring 通过 DI 容器管理 Bean 的创建、配置和组装。\n\n## 2. Bean 生命周期\n\n```\n实例化 → 属性赋值 → BeanNameAware → BeanFactoryAware \n→ BeanPostProcessor.postProcessBeforeInitialization → @PostConstruct \n→ InitializingBean.afterPropertiesSet → init-method \n→ BeanPostProcessor.postProcessAfterInitialization → 就绪\n→ @PreDestroy → DisposableBean.destroy → destroy-method\n```\n\n## 3. 循环依赖 — 三级缓存\n\n```\nsingletonObjects     (一级)：完全初始化的 Bean\nearlySingletonObjects(二级)：早期引用（已实例化但未属性填充）\nsingletonFactories   (三级)：ObjectFactory，可生成代理对象\n```\n\nA → B → A 的循环依赖解决：A 实例化 → 三级缓存存 A 的 ObjectFactory → B 创建时需要 A → 从三级缓存拿 A 的早期引用 → B 完成 → A 注入 B 完成。\n\n**构造器注入不能解决循环依赖**（因为还没有实例引用可缓存）。', 'Java', '-', '-', 'general', 0);


-- 2. Spring AOP
INSERT INTO t_problem (title, description, difficulty, weight, status, author_id) VALUES
('Spring AOP 原理与动态代理', '# Spring AOP\n\n## 核心考点\n1. AOP 概念：Joinpoint / Pointcut / Advice / Aspect / Weaving\n2. JDK 动态代理 vs CGLIB 代理\n3. Spring 默认用 JDK 代理（有接口），否则用 CGLIB；Spring Boot 2.0+ 默认 CGLIB\n4. @Transactional 的原理：AOP + ThreadLocal + 事务管理器\n5. AOP 失效场景：自调用（this.method()）、非 public 方法\n\n## 期望回答时长\n6-8 分钟', 'Medium', 5, 'published', 1);

SET @p_id = LAST_INSERT_ID();
INSERT INTO t_problem_tag (problem_id, tag_id) VALUES (@p_id, (SELECT id FROM t_tag WHERE name='Spring AOP'));

INSERT INTO t_solution (problem_id, title, content, language, time_complexity, space_complexity, approach, sort_order) VALUES
(@p_id, '标准解答', '# Spring AOP\n\n## 1. 两种代理\n\n| 维度 | JDK 动态代理 | CGLIB |\n|------|-------------|-------|\n| 机制 | 反射，基于接口 | 字节码增强，继承目标类 |\n| 限制 | 目标必须实现接口 | 不能代理 final 类/方法 |\n| 性能 | 创建快，调用慢 | 创建慢，调用快 |\n\n## 2. AOP 失效场景\n\n```java\n@Service\npublic class UserService {\n    @Transactional\n    public void methodA() {\n        this.methodB();  // ✗ 自调用不走代理！\n    }\n\n    @Transactional(propagation = Propagation.REQUIRES_NEW)\n    public void methodB() { }\n}\n```\n\n解决：注入自己 / AopContext.currentProxy() / 拆到另一个 Bean。\n\n## 3. @Transactional 原理\n\nAOP 切面 → TransactionInterceptor → PlatformTransactionManager：\n- 方法开始：开启事务（绑定到 ThreadLocal）\n- 方法正常结束：commit\n- 方法抛 RuntimeException/Error：rollback（checked exception 默认不回滚，需 rollbackFor 指定）', 'Java', '-', '-', 'general', 0);


-- 3. Spring MVC
INSERT INTO t_problem (title, description, difficulty, weight, status, author_id) VALUES
('Spring MVC 请求处理流程', '# Spring MVC\n\n## 核心考点\n1. DispatcherServlet → HandlerMapping → HandlerAdapter → Controller → ViewResolver\n2. 拦截器（Interceptor）vs 过滤器（Filter）\n3. 统一异常处理：@ControllerAdvice + @ExceptionHandler\n\n## 期望回答时长\n4-5 分钟', 'Medium', 3, 'published', 1);

SET @p_id = LAST_INSERT_ID();
INSERT INTO t_problem_tag (problem_id, tag_id) VALUES (@p_id, (SELECT id FROM t_tag WHERE name='Spring IOC'));

INSERT INTO t_solution (problem_id, title, content, language, time_complexity, space_complexity, approach, sort_order) VALUES
(@p_id, '标准解答', '# Spring MVC\n\n## 1. 请求流程\n\n```\n请求 → DispatcherServlet → HandlerMapping（找到 Controller）\n    → HandlerAdapter（执行方法）→ Controller（处理业务）\n    → ViewResolver（解析视图）→ 响应\n```\n\n## 2. Filter vs Interceptor\n\n| 维度 | Filter | Interceptor |\n|------|--------|-------------|\n| 容器 | Servlet 容器 | Spring 容器 |\n| 范围 | 所有请求 | 只拦截 Controller |\n| 能力 | 只修改 request/response | 可访问 Handler 方法、参数 |\n\n执行顺序：Filter → Interceptor → AOP → Controller。', 'Java', '-', '-', 'general', 0);


-- 4. Spring Boot 自动配置
INSERT INTO t_problem (title, description, difficulty, weight, status, author_id) VALUES
('Spring Boot 自动配置原理', '# Spring Boot 自动配置\n\n## 核心考点\n1. @SpringBootApplication = @Configuration + @EnableAutoConfiguration + @ComponentScan\n2. @EnableAutoConfiguration → @Import(AutoConfigurationImportSelector)\n3. spring.factories → 加载所有自动配置类\n4. @Conditional 系列：@ConditionalOnClass / @ConditionalOnMissingBean 等条件注解\n5. 自定义 Starter\n\n## 期望回答时长\n5-6 分钟', 'Medium', 4, 'published', 1);

SET @p_id = LAST_INSERT_ID();
INSERT INTO t_problem_tag (problem_id, tag_id) VALUES (@p_id, (SELECT id FROM t_tag WHERE name='Spring Boot 自动配置'));

INSERT INTO t_solution (problem_id, title, content, language, time_complexity, space_complexity, approach, sort_order) VALUES
(@p_id, '标准解答', '# Spring Boot 自动配置\n\n## 1. 核心注解\n\n```java\n@SpringBootApplication  // 包含以下三个\n  ├─ @SpringBootConfiguration  // = @Configuration\n  ├─ @EnableAutoConfiguration  // 启用自动配置\n  └─ @ComponentScan             // 扫描当前包及子包\n```\n\n## 2. 自动配置原理\n\n```\n@EnableAutoConfiguration\n  → @Import(AutoConfigurationImportSelector)\n    → 读取 META-INF/spring/org.springframework.boot.autoconfigure.AutoConfiguration.imports\n      → 加载 144+ 自动配置类\n        → @ConditionalOnXxx 条件过滤\n          → 创建 Bean\n```\n\n## 3. 自定义 Starter\n\n1. 创建 autoconfigure 模块，写配置类 + @ConditionalOnXxx\n2. 创建 starter 模块，pom 依赖 autoconfigure\n3. 在 META-INF/spring/xxx.imports 注册配置类', 'Java', '-', '-', 'general', 0);


-- 5-10: MyBatis, 事务, Bean生命周期, 设计模式, SpringCloud基础
INSERT INTO t_problem (title, description, difficulty, weight, status, author_id) VALUES
('MyBatis 核心原理：插件拦截与动态 SQL', '# MyBatis 核心原理\n\n## 核心考点\n1. MyBatis 执行流程：SqlSession → Executor → StatementHandler → ResultSetHandler\n2. 四大插件拦截点：Executor、ParameterHandler、StatementHandler、ResultSetHandler\n3. 分页插件原理：拦截 Executor.query → 添加 limit 语句\n4. 一级缓存（SqlSession）、二级缓存（Mapper）\n5. #{} vs ${} ：预编译 vs 字符串拼接（SQL 注入风险）\n\n## 期望回答时长\n5-7 分钟', 'Medium', 3, 'published', 1);

SET @p_id = LAST_INSERT_ID();
INSERT INTO t_problem_tag (problem_id, tag_id) VALUES (@p_id, (SELECT id FROM t_tag WHERE name='Spring AOP'));

INSERT INTO t_solution (problem_id, title, content, language, time_complexity, space_complexity, approach, sort_order) VALUES
(@p_id, '标准解答', '# MyBatis\n\n## 1. 执行流程\n\n```\nSqlSession.openSession() \n  → Executor (CachingExecutor 包装)\n    → StatementHandler (ParameterHandler 设置参数)\n      → JDBC Statement\n        → ResultSetHandler 映射结果\n```\n\n## 2. 分页插件（PageHelper）原理\n\n拦截 Executor.query() → 在 SQL 执行前，提取原 SQL，拼接 \"LIMIT ?, ?\" → 执行并包装结果。\n\n## 3. #{} vs ${}\n\n| 语法 | 机制 | 安全 |\n|------|------|------|\n| #{ } | PreparedStatement 占位符 | ✓ 防止 SQL 注入 |\n| ${ } | 直接字符串拼接 | ✗ 有注入风险（仅用于表名/列名等动态标识符） |', 'Java', '-', '-', 'general', 0);


INSERT INTO t_problem (title, description, difficulty, weight, status, author_id) VALUES
('Spring 事务传播行为与失效场景', '# Spring 事务\n\n## 核心考点\n1. 7 种传播行为：REQUIRED / REQUIRES_NEW / NESTED / SUPPORTS 等\n2. 事务失效的 5 个经典场景\n3. 编程式事务 vs 声明式事务\n\n## 期望回答时长\n4-5 分钟', 'Medium', 4, 'published', 1);

SET @p_id = LAST_INSERT_ID();
INSERT INTO t_problem_tag (problem_id, tag_id) VALUES (@p_id, (SELECT id FROM t_tag WHERE name='Spring AOP'));

INSERT INTO t_solution (problem_id, title, content, language, time_complexity, space_complexity, approach, sort_order) VALUES
(@p_id, '标准解答', '# Spring 事务\n\n## 1. 传播行为\n\n| 行为 | 说明 |\n|------|------|\n| REQUIRED（默认） | 有则加入，无则新建 |\n| REQUIRES_NEW | 总是新建，挂起当前 |\n| NESTED | 嵌套事务，独立回滚 |\n| SUPPORTS | 有则加入，无则非事务 |\n\n## 2. 事务失效 5 大场景\n\n1. **自调用**：this.method() 不经过代理\n2. **非 public 方法**：CGLIB 不能代理 private/protected\n3. **异常被 catch**：异常吃掉了，AOP 不知道要回滚\n4. **checked exception**：默认只回滚 RuntimeException\n5. **数据库不支持事务**：MyISAM 引擎', 'Java', '-', '-', 'general', 0);


INSERT INTO t_problem (title, description, difficulty, weight, status, author_id) VALUES
('Bean 的完整生命周期与后置处理器', '# Bean 生命周期\n\n## 核心考点\n1. 完整生命周期流程\n2. BeanPostProcessor：对所有 Bean 的前/后置处理\n3. BeanFactoryPostProcessor：Bean 定义加载后的后置处理\n4. @PostConstruct vs InitializingBean vs init-method 的执行顺序\n\n## 期望回答时长\n4-5 分钟', 'Medium', 3, 'published', 1);

SET @p_id = LAST_INSERT_ID();
INSERT INTO t_problem_tag (problem_id, tag_id) VALUES (@p_id, (SELECT id FROM t_tag WHERE name='Spring IOC'));

INSERT INTO t_solution (problem_id, title, content, language, time_complexity, space_complexity, approach, sort_order) VALUES
(@p_id, '标准解答', '# Bean 生命周期\n\n关键阶段：\n1. **实例化**（反射调用构造器）\n2. **属性注入**（@Autowired 等）\n3. **Aware 接口回调**（BeanNameAware / BeanFactoryAware / ApplicationContextAware）\n4. **BeanPostProcessor.postProcessBeforeInitialization**\n5. **@PostConstruct** 回调\n6. **InitializingBean.afterPropertiesSet**\n7. **自定义 init-method**\n8. **BeanPostProcessor.postProcessAfterInitialization**（AOP 代理在这里创建！）\n9. 就绪\n10. 销毁：@PreDestroy → DisposableBean.destroy → destroy-method\n\n**面试要点**：AOP 代理在第 8 步创建——这也是为什么自调用不走代理的原因（this 是原始对象不是代理）。', 'Java', '-', '-', 'general', 0);


INSERT INTO t_problem (title, description, difficulty, weight, status, author_id) VALUES
('Spring 中用到的设计模式', '# Spring 中的设计模式\n\n## 核心考点\n1. 工厂模式：BeanFactory\n2. 单例模式：默认 scope=singleton（三级缓存实现，非传统单例）\n3. 代理模式：AOP\n4. 模板方法：JdbcTemplate、RestTemplate\n5. 观察者模式：ApplicationEvent\n6. 策略模式：Resource 接口的不同实现\n7. 适配器模式：HandlerAdapter\n\n## 期望回答时长\n3-4 分钟', 'Easy', 3, 'published', 1);

SET @p_id = LAST_INSERT_ID();
INSERT INTO t_problem_tag (problem_id, tag_id) SELECT @p_id, id FROM t_tag WHERE name IN ('Spring IOC', 'Spring AOP');

INSERT INTO t_solution (problem_id, title, content, language, time_complexity, space_complexity, approach, sort_order) VALUES
(@p_id, '标准解答', '# Spring 中的设计模式\n\n| 模式 | Spring 中的应用 |\n|------|----------------|\n| 工厂方法 | BeanFactory.createBean() |\n| 单例 | 默认 scope=singleton（通过容器保证唯一） |\n| 代理 | AOP，@Transactional，@Async |\n| 模板方法 | JdbcTemplate，RestTemplate，JmsTemplate |\n| 观察者 | ApplicationEvent + ApplicationListener |\n| 策略 | Resource（ClassPath/FileSystem/URL） |\n| 适配器 | HandlerAdapter（适配不同 Controller） |\n| 责任链 | Filter Chain，Interceptor Chain |\n| 建造者 | UriComponentsBuilder，MockMvcBuilders |\n\n**面试技巧**：不要只列举，要能挑 2-3 个深入讲（推荐：代理模式、模板方法、观察者）。', 'Java', '-', '-', 'general', 0);


INSERT INTO t_problem (title, description, difficulty, weight, status, author_id) VALUES
('Spring Cloud 微服务核心组件', '# Spring Cloud 微服务\n\n## 核心考点\n1. 注册中心：Nacos / Eureka / Consul\n2. 配置中心：Nacos Config / Spring Cloud Config\n3. 服务调用：OpenFeign + LoadBalancer\n4. 网关：Gateway（WebFlux，替代 Zuul）\n5. 熔断降级：Sentinel / Resilience4j\n6. 分布式事务：Seata\n\n## 期望回答时长\n4-5 分钟', 'Medium', 2, 'published', 1);

SET @p_id = LAST_INSERT_ID();
INSERT INTO t_problem_tag (problem_id, tag_id) VALUES (@p_id, (SELECT id FROM t_tag WHERE name='Spring Boot 自动配置'));

INSERT INTO t_solution (problem_id, title, content, language, time_complexity, space_complexity, approach, sort_order) VALUES
(@p_id, '标准解答', '# Spring Cloud\n\n## 1. 核心架构\n\n```\n客户端 → Gateway（网关/路由/限流）\n          → Nacos（注册中心 + 配置中心）\n            → Service A → OpenFeign → Service B\n                                    ├─ Sentinel（熔断降级）\n                                    └─ Seata（分布式事务）\n```\n\n## 2. 组件对比\n\n| 功能 | Spring Cloud 官方 | Alibaba | Netflix（已停更） |\n|------|-------------------|---------|-------------------|\n| 注册中心 | - | Nacos | Eureka |\n| 配置中心 | Config | Nacos | Archaius |\n| 网关 | Gateway | - | Zuul |\n| 熔断 | Resilience4j | Sentinel | Hystrix |\n\nSpring Cloud Alibaba 已是国内微服务主流选择。', 'Java', '-', '-', 'general', 0);


INSERT INTO t_problem (title, description, difficulty, weight, status, author_id) VALUES
('Spring 循环依赖与三级缓存详解', '# Spring 循环依赖\n\n## 核心考点\n1. 循环依赖的两种类型：构造器注入（无法解决）vs Setter 注入（可以解决）\n2. 三级缓存的作用和原理\n3. 为什么需要三级而不是两级？AOP 代理\n4. 原型作用域（prototype）为什么不能解决循环依赖？\n\n## 期望回答时长\n5-6 分钟', 'Hard', 4, 'published', 1);

SET @p_id = LAST_INSERT_ID();
INSERT INTO t_problem_tag (problem_id, tag_id) VALUES (@p_id, (SELECT id FROM t_tag WHERE name='Spring IOC'));

INSERT INTO t_solution (problem_id, title, content, language, time_complexity, space_complexity, approach, sort_order) VALUES
(@p_id, '标准解答', '# Spring 循环依赖\n\n## 1. 三级缓存\n\n```java\n// 一级：完全就绪的 Bean\nMap<String, Object> singletonObjects\n\n// 二级：早期引用（已创建但未填充属性）\nMap<String, Object> earlySingletonObjects\n\n// 三级：ObjectFactory（能生成代理对象）\nMap<String, ObjectFactory<?>> singletonFactories\n```\n\n## 2. 解决流程（A ⇄ B）\n\n```\n① A 实例化 → 放入三级缓存（ObjectFactory）\n② A 填充属性，发现需要 B\n③ B 实例化 → 填充属性，发现需要 A → 从三级缓存获取 A 的 ObjectFactory\n④ ObjectFactory.getObject() 可能返回 A 的代理（如果 A 需要 AOP）\n⑤ 结果放入二级缓存，从三级移除\n⑥ B 注入 A 的早期引用 → B 初始化完成 → 放入一级缓存\n⑦ 回到 A，注入 B → A 初始化完成 → 放入一级缓存\n```\n\n## 3. 为什么需要三级缓存？\n\n如果只有两级（一级 + 二级），当 A 需要 AOP 代理时，存入二级的是原始 A，注入 B 的是原始对象——AOP 失效！\n\n三级缓存的 ObjectFactory 可以在**获取时**调用 BeanPostProcessor 生成代理对象，保证注入的是代理。', 'Java', '-', '-', 'optimal', 0);


SELECT 'Batch 5: Spring 10 题导入完成!' AS message;
