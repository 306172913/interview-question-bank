USE interview_question_bank;

-- ============================================================
-- Batch 5: 题目 41-50 Spring 全家桶
-- 包含: IOC, AOP, SpringMVC, SpringBoot自动配置, MyBatis,
--       事务传播, Bean生命周期, 设计模式, SpringCloud, 循环依赖
-- ============================================================

-- ============================================================
-- 题目 41: Spring IOC 容器与依赖注入原理 (solution_id=42)
-- ============================================================

INSERT INTO t_key_point (solution_id, sort_order, title, brief, weight) VALUES
(42, 1, 'IOC 与 DI 的关系', 'IOC（控制反转）是思想：将对象创建和依赖管理的控制权从程序代码反转到容器。DI（依赖注入）是 IOC 的实现方式：容器将依赖对象注入到目标对象中（构造器注入/Setter 注入/字段注入）。Spring 通过 BeanFactory 和 ApplicationContext 实现 IOC 容器。', 'P0'),
(42, 2, 'BeanFactory vs ApplicationContext', 'BeanFactory：底层容器接口，提供基本的 DI 功能，延迟初始化 Bean（首次 getBean 才创建）。ApplicationContext：BeanFactory 的子接口，提供更多企业级功能（国际化、事件发布、资源加载、AOP、Web 上下文等）。启动时预初始化单例 Bean（可通过 lazy-init 延迟）。', 'P0'),
(42, 3, '三种依赖注入方式', '构造器注入：通过构造方法传入依赖（推荐，不可变、不依赖反射、方便测试）。Setter 注入：通过 setter 方法注入（可选依赖，可重配）。字段注入（@Autowired 在字段上）：最方便但最不推荐（难测试、隐藏依赖、依赖反射、可能导致 NullPointer）。Spring 4.3+ 推荐构造器注入（官方立场）。', 'P1'),
(42, 4, 'Bean 的作用域（Scope）', 'singleton（默认）：容器中只有一个实例，全局共享。prototype：每次获取都创建新实例，容器不管理完整生命周期。request / session / application / websocket：仅在 Web 环境中有效。注意：prototype Bean 注入到 singleton Bean 中时，由于 singleton 初始化时注入一次 prototype，之后不会重新获取，可能产生"prototype 失效"问题。', 'P1'),
(42, 5, '@Autowired vs @Resource vs @Inject', '@Autowired：Spring 注解，默认按类型注入，配合 @Qualifier 按名称。@Resource：JSR-250 标准，默认按名称，找不到按类型（不推荐混用）。@Inject：JSR-330 标准，需要额外依赖 javax.inject，功能与 @Autowired 类似但更标准。推荐项目内统一使用 @Autowired。', 'P1'),
(42, 6, 'IOC 容器的启动流程', '大致流程：1. 加载配置文件/扫描注解（BeanDefinitionReader 读取配置生成 BeanDefinition）。2. BeanFactoryPostProcessor 扩展点（如 PropertySourcesPlaceholderConfigurer 处理 ${} 占位符）。3. 实例化 Bean（反射）。4. Bean 属性填充（依赖注入）。5. BeanPostProcessor 前后处理（AOP 代理等）。6. 初始化回调。7. 容器就绪。', 'P2');

INSERT INTO t_follow_up (solution_id, parent_id, depth, sort_order, trigger_context, question, hint, reference_answer, difficulty) VALUES
(42, NULL, 1, 1, 'Spring IOC 有什么好处？不用 IOC 行不行？', 'IOC 的价值', '解耦 + 可测试 + 易管理', '好处：1. 解耦：对象不再自己管理依赖，依赖关系由容器管理，代码更干净。2. 可测试：依赖可轻松 mock 注入，单元测试不需要启动 Spring 容器。3. 统一管理：Bean 的生命周期、作用域、AOP 增强等由容器统一管理。4. 配置灵活：通过注解/配置文件切换实现，无需改代码。不用 IOC：小型项目可以手动 new+组装，但项目变大后依赖关系复杂化，手动管理变得不可维护。这是"简单 vs 灵活"的权衡。', 'medium'),
(42, NULL, 1, 2, 'Spring 的 Bean 是线程安全的吗？', 'Bean 线程安全', '取决于 Scope 和状态', 'singleton Bean 是共享的，如果 Bean 持有可变状态（成员变量），则不是线程安全。Spring 容器不负责线程安全，只负责创建和管理 Bean。prototype Bean 每次创建新实例，但也不保证线程安全（取决于并发代码）。最佳实践：Controller/Service/Repository 层 Bean 保持无状态（不存成员变量），需要状态时使用 ThreadLocal 或作用域为 request/session。', 'medium'),
(42, NULL, 1, 3, '构造器注入 vs 字段注入，为什么 Spring 官方推荐构造器注入？', '注入方式选择', '不可变性、可测试性、显式依赖', '原因：1. 不可变性：构造器注入的字段可以声明为 final（一次赋值不可变）。2. 可测试性：单元测试中可以直接 new 对象传参，不需要反射和 Spring 容器。3. 显式依赖：构造器参数明确声明依赖，依赖太多时构造器就"撑大了"（提示重构）。4. 防止 NPE：构造器注入保证依赖不为 null（构造器执行在字段使用之前）。字段注入的缺点：依赖隐藏、需要反射、测试时需要 @SpringBootTest 重量级启动。', 'medium'),
(42, NULL, 1, 4, 'Spring 是如何解决 Bean 的循环依赖的？', '循环依赖的解决', '三级缓存', 'Spring 通过三级缓存解决 singleton Bean 的构造器注入之后的循环依赖（Setter 注入/字段注入的循环依赖）：1. singletonObjects（一级缓存）：完全创建好的 Bean。2. earlySingletonObjects（二级缓存）：早期引用（已实例化但未完成属性填充）。3. singletonFactories（三级缓存）：ObjectFactory 可提前暴露 Bean 的引用。A 和 B 循环依赖时：A 实例化→三级缓存→属性注入 B→B 实例化→B 属性注入 A（从三级缓存拿到 A 的早期引用）→B 初始化完成→A 拿到完整 B→A 初始化完成。但构造器注入的循环依赖无法解决（因为构造器调用在实例化阶段，此时 Bean 还没暴露到三级缓存）。', 'hard');

INSERT INTO t_extended_knowledge (solution_id, type_code, sort_order, title, description, payload) VALUES
(42, 'RELATED_PROBLEM', 1, 'Spring 循环依赖与三级缓存详解', 'IOC 容器解决循环依赖是面试重点，三级缓存的设计是理解 Spring 容器内部机制的关键。', '{"problemId": 50}'),
(42, 'JDK_SOURCE', 2, 'DefaultListableBeanFactory 源码', 'DefaultListableBeanFactory 是 Spring IOC 的核心实现类。getBean → doGetBean → createBean → doCreateBean 是整个 Bean 创建的主流程。', '{"classPath": "org.springframework.beans.factory.support.DefaultListableBeanFactory"}'),
(42, 'RELATED_CONCEPT', 3, 'DI 容器的替代：Dagger2 / Guice', 'Google Guice 是轻量级 DI 框架，Dagger2 是编译期 DI（Android 主流）——在编译期生成工厂代码而非运行时反射，性能更高。', '{"concept": "Guice-Dagger"}'),
(42, 'RELATED_PROBLEM', 4, 'Bean 的完整生命周期与后置处理器', 'IOC 容器管理 Bean 的完整生命周期，理解生命周期才能理解 Spring 的扩展机制（BeanPostProcessor 等）。', '{"problemId": 47}'),
(42, 'REAL_WORLD', 5, 'Spring Boot 中 @Configuration 和 @Component 的区别', '@Configuration 中的 @Bean 方法会被 CGLIB 代理，确保单例（方法内调用另一个 @Bean 方法返回的是容器中的单例而非新对象）。@Component 中没有这个代理。这是"Full Mode"vs"Lite Mode"的区别。', '{"scenario": "Configuration-vs-Component"}');


-- ============================================================
-- 题目 42: Spring AOP 原理与动态代理 (solution_id=43)
-- ============================================================

INSERT INTO t_key_point (solution_id, sort_order, title, brief, weight) VALUES
(43, 1, '两种代理方式的选用规则', 'JDK 动态代理：目标类实现了接口 → 基于接口生成代理（Proxy.newProxyInstance）。CGLIB 代理：目标类未实现任何接口 → 基于继承生成子类代理（Enhancer）。Spring 默认：实现了接口用 JDK，未实现用 CGLIB。Spring Boot 2.x 默认：无论是否实现接口都用 CGLIB（proxy-target-class=true）。', 'P0'),
(43, 2, 'JDK 动态代理原理', '基于 java.lang.reflect.Proxy 和 InvocationHandler。Proxy 类动态生成一个实现了目标接口的代理类（$Proxy0），所有方法调用转发给 InvocationHandler.invoke。在 invoke 中织入增强逻辑。限制：目标类必须实现接口，代理对象不再是目标类的实例。', 'P0'),
(43, 3, 'CGLIB 代理原理', '基于 ASM 字节码框架动态生成目标类的子类。代理类继承目标类，重写父类方法，方法调用时先执行 MethodInterceptor.intercept 织入增强。限制：final 类/方法不能被代理，构造器会被调用两次（第一次生成子类实例，第二次 CGLIB 内部机制）。', 'P1'),
(43, 4, 'AOP 核心概念', 'Aspect（切面）：@Aspect + 增强逻辑。JoinPoint（连接点）：方法执行点。Pointcut（切点）：匹配连接点的表达式（execution/@annotation/within）。Advice（通知）：@Before/@After/@Around/@AfterReturning/@AfterThrowing。Weaving（织入）：将切面应用到目标对象的过程（Spring 采用运行时代理织入）。', 'P0'),
(43, 5, 'Spring AOP vs AspectJ', 'Spring AOP：运行时动态代理，只支持方法级别的拦截，集成简单，性能略低（代理 + 反射）。AspectJ：编译时/类加载时织入（修改字节码），支持字段、构造器等更细粒度拦截，性能更高，但需要额外的编译器/Java Agent。Spring 集成了 AspectJ 的注解和切点表达式语法（@Aspect、@Pointcut），但不使用 AspectJ 的织入器。', 'P1'),
(43, 6, 'AOP 的执行顺序', '多切面顺序：@Order 或实现 Ordered 接口。正常执行：@Around 前半 → @Before → 方法体 → @AfterReturning / @AfterThrowing → @After → @Around 后半。@Around 最外，@After 类似 finally（无论异常都执行），@AfterReturning 只在正常返回时执行。同类中方法内部调用不触发 AOP（因为绕过了代理，是 this.method 不是代理对象调用）。', 'P1');

INSERT INTO t_follow_up (solution_id, parent_id, depth, sort_order, trigger_context, question, hint, reference_answer, difficulty) VALUES
(43, NULL, 1, 1, 'JDK 动态代理和 CGLIB 代理的性能对比？', '代理性能', 'JDK 创建快，CGLIB 执行快', '早期（JDK 1.6-）CGLIB 代理执行速度比 JDK 代理快约 10 倍（因为 JDK 代理用反射，CGLIB 用类似直接调用的方式）。但 JDK 7+ 对反射做了大量优化（MethodHandle、inflation 机制），JDK 8+ 两者性能差距已很小（5-10% 以内）。但在代理创建速度上 JDK 更快（不需要字节码生成和类加载）。结论：现代 JVM 下两者性能差异不大，选择取决于场景（是否有接口）。', 'medium'),
(43, NULL, 1, 2, '为什么同类中方法内部调用 AOP 不生效？', 'AOP 失效经典问题', 'this.method 绕过了代理', 'AOP 是通过代理对象实现的。当在类内部通过 this.method() 调用另一个方法时，调用的是目标对象（this）的方法，而不是代理对象的方法。代理对象的外层增强逻辑没有被触发。解决方案：1. 通过 AopContext.currentProxy() 获取当前代理对象再调用。2. 将方法抽取到另一个 Bean 中。3. 使用 AspectJ 的 LTW（Load-Time Weaving）代替动态代理。Spring 的 @Transactional 自调用失效也是这个原因。', 'medium'),
(43, NULL, 1, 3, '@Transactional 的 AOP 原理是什么？', '事务的 AOP 实现', 'Spring 事务的本质是 AOP', 'Spring 事务通过 AOP 实现。当方法标注 @Transactional 时：1. 容器为该 Bean 创建代理。2. 代理对象在方法执行前通过 TransactionInterceptor 开启事务。3. 执行业务方法。4. 方法正常返回 → commit；抛异常 → rollback（根据 rollbackFor 判断）。TransactionInterceptor 是 AOP Advice 的实现，切点由 @Transactional 注解的 PointcutAdvisor 定义。所以 @Transactional 失效的原因和 AOP 失效一样：同类调用、非 public 方法、异常被吞、rollbackFor 设置不当。', 'medium'),
(43, NULL, 1, 4, 'AOP 在实际项目中用过哪些场景？', 'AOP 实战', '日志、权限、事务、缓存、限流', '常用场景：1. 统一日志记录（@Around 记录方法入参/出参/耗时）。2. 权限校验（自定义 @RequirePermission 注解，@Before 中校验）。3. 接口限流（自定义 @RateLimit 注解，用 Redis 滑动窗口实现）。4. 缓存（自定义 @Cacheable 类似 Spring Cache 但更灵活）。5. 分布式锁（自定义 @DistributedLock 注解，方法前加 Redis 锁）。6. 参数校验和转换。AOP 的核心价值是"横向关注点"的剥离。', 'easy');

INSERT INTO t_extended_knowledge (solution_id, type_code, sort_order, title, description, payload) VALUES
(43, 'RELATED_PROBLEM', 1, 'Spring 中用到的设计模式', 'AOP 本身就是代理模式的经典应用，理解代理模式有助于理解 AOP 的设计思想。', '{"problemId": 48}'),
(43, 'RELATED_PROBLEM', 2, '代理模式：JDK 动态代理 vs CGLIB', '深入理解两种动态代理的源码实现和性能差异。', '{"problemId": 60}'),
(43, 'JDK_SOURCE', 3, 'JdkDynamicAopProxy 源码', 'JdkDynamicAopProxy 实现了 InvocationHandler，invoke 方法中获取拦截器链（AdvisorChain），递归执行拦截器，最后调用目标方法。', '{"classPath": "org.springframework.aop.framework.JdkDynamicAopProxy"}'),
(43, 'RELATED_CONCEPT', 4, 'AspectJ 的 LTW（Load-Time Weaving）', 'LTW 通过 Java Agent 在类加载时修改字节码织入切面，绕过了动态代理的限制（final 类、内部调用等）。Spring 可通过 @EnableLoadTimeWeaving 开启 LTW。', '{"concept": "AspectJ-LTW"}'),
(43, 'REAL_WORLD', 5, 'MyBatis Mapper 接口的动态代理', 'MyBatis 的 Mapper 接口没有实现类，通过 JDK 动态代理（MapperProxy）将方法调用转发到 SQL Session，是 JDK 动态代理在生产中最经典的应用之一。', '{"scenario": "MyBatis-MapperProxy"}');


-- ============================================================
-- 题目 43: Spring MVC 请求处理流程 (solution_id=44)
-- ============================================================

INSERT INTO t_key_point (solution_id, sort_order, title, brief, weight) VALUES
(44, 1, 'DispatcherServlet 是核心', '所有请求进入 DispatcherServlet（前端控制器），它协调各组件完成请求处理。Spring MVC 基于"分发"模式而非传统的 Servlet 一对一映射，所有请求由一个 Servlet 统一调度。', 'P0'),
(44, 2, '标准请求处理流程（9 步）', '1. 用户请求 → DispatcherServlet。2. DispatcherServlet → HandlerMapping 找到 Handler（Controller 方法）。3. HandlerMapping 返回 HandlerExecutionChain（Handler + 拦截器列表）。4. DispatcherServlet → HandlerAdapter 执行 Handler。5. HandlerAdapter 执行 Handler（Controller 方法）。6. Handler 返回 ModelAndView。7. DispatcherServlet → ViewResolver 解析视图。8. ViewResolver 返回 View。9. View 渲染并返回响应。', 'P0'),
(44, 3, 'HandlerMapping 与 @RequestMapping', 'HandlerMapping 负责根据请求 URL 找到对应的处理器。Spring 默认使用 RequestMappingHandlerMapping（扫描 @Controller 和 @RequestMapping 注解建立映射关系）。其他实现：BeanNameUrlHandlerMapping（旧式）、SimpleUrlHandlerMapping。', 'P1'),
(44, 4, 'HandlerAdapter 的作用', 'HandlerAdapter 是适配器模式的实现：不同的 Handler（Controller、HttpRequestHandler、Servlet）有不同的调用方式，HandlerAdapter 统一调用接口。RequestMappingHandlerAdapter 处理 @RequestMapping 方法，负责参数解析和返回值处理。', 'P1'),
(44, 5, '参数解析与返回值处理', '参数解析器（HandlerMethodArgumentResolver）：如 @RequestParam（RequestParamMethodArgumentResolver）、@RequestBody（RequestResponseBodyMethodProcessor）、@PathVariable 等。返回值处理器（HandlerMethodReturnValueHandler）：如 @ResponseBody（RequestResponseBodyMethodProcessor，使用 HttpMessageConverter 序列化）。', 'P1'),
(44, 6, '拦截器（HandlerInterceptor）', 'preHandle（Controller 执行前，返回 false 终止请求）→ Controller 执行 → postHandle（Controller 执行后，视图渲染前）→ afterCompletion（视图渲染后）。与 Filter 的区别：Interceptor 是 Spring 层面的，可以访问 Controller 上下文和方法信息；Filter 是 Servlet 层面的，更底层（请求到达 DispatcherServlet 前就执行）。', 'P2');

INSERT INTO t_follow_up (solution_id, parent_id, depth, sort_order, trigger_context, question, hint, reference_answer, difficulty) VALUES
(44, NULL, 1, 1, 'Filter 和 Interceptor 有什么区别？执行顺序是怎样的？', '请求拦截机制', '层级、作用范围、灵活性', 'Filter：Servlet 规范，在 DispatcherServlet 之前执行，可以拦截所有请求（包括静态资源）。基于回调（doFilter 链）。无法访问 Spring 上下文（如 Controller 方法参数）。Interceptor：Spring 框架层，在 DispatcherServlet 之后执行。可以访问 Handler 和 ModelAndView。基于 AOP 思想。执行顺序：Filter（前）→ DispatcherServlet → Interceptor（pre）→ Controller → Interceptor（post）→ Interceptor（after）→ Filter（后）。', 'medium'),
(44, NULL, 1, 2, 'Spring MVC 如何实现 RESTful API 的 JSON 序列化？', '消息转换', 'HttpMessageConverter', 'Spring 通过 HttpMessageConverter 接口实现请求体和响应体的转换。@RequestBody 读取请求体 → MappingJackson2HttpMessageConverter 将 JSON 反序列化为 Java 对象。@ResponseBody 将 Java 对象 → MappingJackson2HttpMessageConverter 序列化为 JSON 写入响应体。Spring Boot 自动配置了 Jackson（引入 spring-boot-starter-web 即含 jackson-databind）。常用的 Converter 还有 StringHttpMessageConverter（String 转换）。需要 XML 支持加 jackson-dataformat-xml。', 'medium'),
(44, NULL, 1, 3, '@Controller 和 @RestController 有什么区别？', '注解对比', '@RestController = @Controller + @ResponseBody', '@Controller 标记类为 Spring MVC Controller，方法返回字符串默认走视图解析器（找视图模板渲染）。@RestController 是 @Controller + @ResponseBody 的组合注解。所有方法返回值默认写入响应体（JSON/XML），不走视图解析。RESTful API 应用应使用 @RestController。', 'easy'),
(44, NULL, 1, 4, 'Spring MVC 怎么处理统一异常？', '全局异常处理', '@ControllerAdvice + @ExceptionHandler', '使用 @ControllerAdvice（或 @RestControllerAdvice）标注全局异常处理类，方法上用 @ExceptionHandler 指定处理的异常类型。可以定义多个 @ExceptionHandler 方法处理不同异常。优先级：@Controller 内部的 @ExceptionHandler > @ControllerAdvice 的全局 Handler。结合自定义异常和统一返回体，可以实现优雅的异常处理。Spring Boot 还提供了 ErrorController 用于处理 404 等未映射到 Controller 的异常。', 'medium');

INSERT INTO t_extended_knowledge (solution_id, type_code, sort_order, title, description, payload) VALUES
(44, 'RELATED_PROBLEM', 1, 'Spring Boot 自动配置原理', 'Spring Boot 自动配置了 Spring MVC 的 DispatcherServlet、HttpMessageConverter、ViewResolver 等，减少了 XML 配置。', '{"problemId": 44}'),
(44, 'JDK_SOURCE', 2, 'DispatcherServlet.doDispatch 源码', 'doDispatch 是请求处理的核心方法，约 100 行。关键步骤：getHandler → getHandlerAdapter → 执行拦截器 preHandle → handlerAdapter.handle → 执行拦截器 postHandle → processDispatchResult（视图渲染）。', '{"classPath": "org.springframework.web.servlet.DispatcherServlet", "keyMethod": "doDispatch()"}'),
(44, 'RELATED_CONCEPT', 3, 'Reactive Stack：Spring WebFlux', 'Spring WebFlux 是 Spring 5 引入的响应式 Web 框架，替代传统的 Servlet 栈。基于 Reactor，非阻塞 IO。Controller 方法返回 Mono/Flux。与 Spring MVC 共享相同的注解模型但执行模型完全不同。', '{"concept": "Spring-WebFlux"}'),
(44, 'REAL_WORLD', 4, '嵌入式 Tomcat 与 Spring MVC 的关系', 'Spring Boot 内嵌 Tomcat，自动创建 TomcatServletWebServerFactory 并启动。DispatcherServlet 被注册到嵌入式 Tomcat 上，消除了传统的 web.xml 和外置 Servlet 容器。', '{"scenario": "Embedded-Tomcat"}'),
(44, 'RELATED_CONCEPT', 5, 'Servlet 3.0+ 异步请求', 'Servlet 3.0 引入了 AsyncContext 支持异步处理。Spring MVC 通过 DeferredResult 和 Callable 支持异步 Controller 方法。异步模式下 Servlet 线程不会阻塞，提高了吞吐量。', '{"concept": "Async-Servlet"}');


-- ============================================================
-- 题目 44: Spring Boot 自动配置原理 (solution_id=45)
-- ============================================================

INSERT INTO t_key_point (solution_id, sort_order, title, brief, weight) VALUES
(45, 1, '@SpringBootApplication 的三个核心注解', '@SpringBootConfiguration（= @Configuration，标记配置类）+ @EnableAutoConfiguration（开启自动配置）+ @ComponentScan（组件扫描，默认扫当前包及子包）。这三个注解的组合实现了 Spring Boot 的"零配置"启动。', 'P0'),
(45, 2, '@EnableAutoConfiguration 与 AutoConfigurationImportSelector', '@EnableAutoConfiguration 通过 @Import(AutoConfigurationImportSelector.class) 导入自动配置类。AutoConfigurationImportSelector 读取 META-INF/spring/org.springframework.boot.autoconfigure.AutoConfiguration.imports 文件（Spring Boot 2.7 之前是 spring.factories），加载所有候选自动配置类。', 'P0'),
(45, 3, '@Conditional 条件装配机制', '自动配置类通过条件注解控制是否生效：@ConditionalOnClass（类存在时生效）、@ConditionalOnMissingBean（Bean 不存在时生效）、@ConditionalOnProperty（配置属性满足时生效）、@ConditionalOnWebApplication（Web 环境时生效）等。例如 DataSourceAutoConfiguration：只有 classpath 有 DataSource 类且没有自定义 DataSource Bean 时才配置。', 'P0'),
(45, 4, '自动配置的"覆盖"机制', 'Spring Boot 的自动配置遵循"约定优于配置"：提供默认配置，但用户可覆盖。通过 @ConditionalOnMissingBean，自动配置在用户自定义 Bean 存在时自动退让。用户可以：1. 自己定义同类型 Bean 覆盖。2. 通过 application.yml 配置属性覆盖。3. 通过 exclude 排除特定自动配置类（@EnableAutoConfiguration(exclude=...)）。', 'P1'),
(45, 5, 'Starter 机制与起步依赖', '每个 starter 是一个"依赖集合"，如 spring-boot-starter-web 包含 Tomcat + Spring MVC + Jackson 等一整套 Web 开发需要的依赖。starter 本身是一个空 jar（只有 pom.xml），核心是通过传递依赖引入自动配置模块。命名规范：官方 spring-boot-starter-xxx，第三方 xxx-spring-boot-starter。', 'P1'),
(45, 6, 'application.yml 的属性绑定原理', '@ConfigurationProperties 注解将配置文件属性绑定到 Java Bean。底层通过 ConfigurationPropertiesBindingPostProcessor（BeanPostProcessor 实现）在 Bean 初始化时绑定。@EnableConfigurationProperties 将配置属性类注册为 Bean。松散绑定（camelCase/kebab-case/underscore 自动映射）使配置更灵活。', 'P2');

INSERT INTO t_follow_up (solution_id, parent_id, depth, sort_order, trigger_context, question, hint, reference_answer, difficulty) VALUES
(45, NULL, 1, 1, '自定义一个 Spring Boot Starter 需要哪些步骤？', 'Starter 开发实战', 'auto-configuration + starter 两个模块', '1. 创建 autoconfigure 模块：编写自动配置类，使用 @Configuration + @ConditionalOnXxx 注解。2. 创建 starter 模块：空的 pom.xml，依赖 autoconfigure 模块和所需的第三方库。3. 在 autoconfigure 模块的 META-INF/spring/xxx.imports 文件中注册自动配置类。4. 可选：创建 @EnableXxx 注解（内部 @Import 自动配置类）。5. 发布 Maven 仓库。核心：让使用者只需引入 starter 依赖即可自动生效。', 'medium'),
(45, NULL, 1, 2, 'Spring Boot 的自动配置和 @Configuration 配置类有什么区别？', '自动配置 vs 手动配置', '自动化 vs 显式声明', '自动配置是"有条件地自动生效"的 @Configuration 类。用户自己写的 @Configuration 类总是生效（除非被 @Profile/@Conditional 限制）。自动配置类通过 AutoConfigurationImportSelector 加载并通过 @ConditionalOnClass/MissingBean 等条件动态决定是否生效。自动配置的优先级低于用户显式配置（@ConditionalOnMissingBean 保证用户自定义优先）。', 'medium'),
(45, NULL, 1, 3, 'Spring Boot 是如何实现"一键启动"嵌入式 Web 服务器的？', '嵌入式容器的自动配置', 'ServletWebServerApplicationContext', '1. Spring Boot 检测 classpath 有 Tomcat/Jetty/Undertow 的类（@ConditionalOnClass）。2. ServletWebServerApplicationContext 在 refresh 时创建 WebServer。3. TomcatServletWebServerFactory 创建嵌入式 Tomcat 实例。4. 将 DispatcherServlet 注册到 Tomcat 中。5. 启动 Tomcat 监听端口。整个过程在 SpringApplication.run() 中的 refreshContext 阶段完成。无需外置 Servlet 容器。', 'medium'),
(45, NULL, 1, 4, 'Spring Boot 的 @ConditionalOnMissingBean 是如何判断 Bean 不存在的？', '条件注解的实现', 'BeanFactory 查询', '@ConditionalOnMissingBean 的 OnBeanCondition 在 @Conditional 处理阶段，通过 BeanFactory.getBeanNamesForType() 判断指定类型的 Bean 是否存在。这发生在 Bean 还未创建的阶段（ConfigurationClassPostProcessor 处理 @Configuration 类时），所以判断依据是 BeanDefinition 注册情况而非 Bean 实例。如果用户先定义了 Bean，BeanDefinition 已注册，自动配置中的 @ConditionalOnMissingBean 就会跳过。', 'hard');

INSERT INTO t_extended_knowledge (solution_id, type_code, sort_order, title, description, payload) VALUES
(45, 'JDK_SOURCE', 1, 'AutoConfigurationImportSelector 源码', '这是自动配置的关键类，实现了 DeferredImportSelector。selectImports 方法加载自动配置类列表，通过 ConfigurationClassParser 处理。', '{"classPath": "org.springframework.boot.autoconfigure.AutoConfigurationImportSelector"}'),
(45, 'RELATED_PROBLEM', 2, 'Spring IOC 容器与依赖注入原理', '自动配置类最终也是注册为 Bean 到 IOC 容器中，理解 IOC 容器是理解自动配置的基础。', '{"problemId": 41}'),
(45, 'RELATED_CONCEPT', 3, 'Spring Boot 3.x 变化：javax → jakarta', 'Spring Boot 3.x 基于 Spring Framework 6，要求 JDK 17+。最大的变化是 javax.* 命名空间迁移到 jakarta.*（Jakarta EE），影响所有 Servlet/JPA/Validation 相关代码。', '{"concept": "Jakarta-EE"}'),
(45, 'REAL_WORLD', 4, 'Spring Boot Actuator 自动配置原理', 'Actuator 通过 HealthIndicator、Metrics、InfoContributor 等接口暴露运维端点。所有端点也通过自动配置加载，可通过 management.endpoints.web.exposure.include 控制。', '{"scenario": "Spring-Boot-Actuator"}'),
(45, 'RELATED_CONCEPT', 5, 'Spring Native 与 AOT 编译', 'Spring Boot 3.0+ 支持 AOT（Ahead-Of-Time）编译，将自动配置在编译期完成（而非运行时扫描），生成 GraalVM Native Image。减少启动时间和内存占用。', '{"concept": "Spring-AOT"}');


-- ============================================================
-- 题目 45: MyBatis 核心原理：插件拦截与动态 SQL (solution_id=46)
-- ============================================================

INSERT INTO t_key_point (solution_id, sort_order, title, brief, weight) VALUES
(46, 1, 'MyBatis 的执行流程', 'SqlSession.openSession() → Executor（CachingExecutor 装饰 BaseExecutor）→ StatementHandler → ParameterHandler（参数设置）→ JDBC Statement → ResultSetHandler（结果映射）。每个环节都支持插件拦截，这是 MyBatis 高度可扩展的架构设计。', 'P0'),
(46, 2, '插件拦截机制：责任链 + 动态代理', 'MyBatis 插件通过实现 Interceptor 接口 + @Intercepts 注解定义拦截点。拦截器在创建目标对象时通过 Plugin.wrap() 包装为 JDK 动态代理。所有插件形成责任链：插件 1 包装 → 插件 2 包装 → ... → 实际对象。可拦截四种对象：Executor、StatementHandler、ParameterHandler、ResultSetHandler。', 'P0'),
(46, 3, '四大拦截器接口的能力边界', 'Executor（update/query/commit/rollback）：可拦截所有 SQL 执行，分页插件（PageHelper）就拦截 Executor.query。StatementHandler（prepare/parameterize）：可拦截 SQL 的预处理和参数设置。ParameterHandler：修改参数（不常用）。ResultSetHandler：修改查询结果（不常用）。Executor 是最常用的拦截点。', 'P1'),
(46, 4, '动态 SQL 的实现原理', 'MyBatis 通过 OGNL 表达式解析 <if> / <choose> / <where> / <foreach> / <trim> 等动态标签。XML 配置被解析为 SqlNode 树（MixedSqlNode、IfSqlNode、ForEachSqlNode 等），运行时根据参数动态拼接 SQL。最终通过 SqlSource.getBoundSql(param) 生成可执行的 BoundSql（SQL + 参数映射）。', 'P1'),
(46, 5, 'Mapper 接口的 JDK 动态代理', 'Mapper 接口没有实现类。MyBatis 通过 MapperProxyFactory 为每个 Mapper 接口创建 JDK 动态代理。代理对象的方法调用被转发到 MapperMethod.execute，它根据 SQL 类型（SELECT/INSERT/UPDATE/DELETE）选择 Executor 方法，传入 MappedStatement 和参数。这是"接口驱动"编程的经典实现。', 'P0'),
(46, 6, '#{} 与 ${} 的致命区别', '#{}：预编译占位符（PreparedStatement ?），防 SQL 注入，自动类型处理。${}：直接字符串拼接，SQL 注入风险极高，只用于动态表名/列名等无法预编译的场景。面试必须明确：#{} 是安全的，${} 能不用就不用，必须用时做严格的白名单校验。', 'P1');

INSERT INTO t_follow_up (solution_id, parent_id, depth, sort_order, trigger_context, question, hint, reference_answer, difficulty) VALUES
(46, NULL, 1, 1, 'MyBatis 的分页插件（PageHelper）是如何实现的？', '分页插件的原理', 'Executor 拦截 + SQL 改写 + 方言适配', 'PageHelper 拦截 Executor.query 方法：1. 在查询前获取分页参数（PageNum + PageSize）。2. 根据数据库方言（MySQL/Oracle/PostgreSQL）改写 SQL：MySQL 在原始 SQL 后拼接 LIMIT ?, ?。3. 执行改写后的 SQL 获取分页数据。4. 执行 Count SQL 获取总数（自动去掉 ORDER BY 以优化性能）。5. 将结果封装为 PageInfo。关键：PageHelper 通过 ThreadLocal 传递分页参数（startPage 方法设置），这是"非侵入式"分页的巧妙设计。', 'medium'),
(46, NULL, 1, 2, 'MyBatis 一级缓存和二级缓存的区别？', '缓存机制', '作用范围不同', '一级缓存（默认开启）：SqlSession 级别缓存，同一 SqlSession 内相同查询只执行一次 SQL。SqlSession close/clearCache 时清空。二级缓存（需手动开启）：Mapper 级别缓存，跨 SqlSession 共享。实体类需实现 Serializable。执行顺序：二级 → 一级 → DB。风险：一级缓存在 Spring 整合后失效（因为每次查询默认开启新 SqlSession）；二级缓存可能导致脏读（多节点环境下缓存不一致），生产慎用。', 'medium'),
(46, NULL, 1, 3, 'MyBatis-Plus 是如何增强 MyBatis 的？', 'MyBatis-Plus 原理', '代码生成 + CRUD 自动注入', 'MyBatis-Plus 增强方式：1. 启动时扫描实体类，自动生成对应的 BaseMapper CRUD 方法的 MappedStatement，注入到 MyBatis 的 Configuration 中（相当于自动帮你写 XML 但不用你写）。2. 通过 MybatisSqlSessionFactoryBean 替换默认 SqlSessionFactory，在初始化阶段自动注入。3. 条件构造器（Wrapper）在运行时动态生成 SQL WHERE 子句。4. 分页插件也是通过 Executor 拦截实现的（比 PageHelper 集成更自然）。核心是"约定优于配置"—扫描实体类约定表名和列名映射。', 'medium'),
(46, NULL, 1, 4, 'MyBatis 和 Hibernate 如何选择？', 'ORM 框架选型', 'SQL 控制力 vs 自动化', 'MyBatis：半自动 ORM，手动写 SQL，对 SQL 有完全控制力，适合复杂查询和 SQL 优化敏感的互联网项目。Hibernate：全自动 ORM，自动生成 SQL（HQL/JPQL → SQL），对象关系映射完整，适合标准化 CRUD 为主的传统项目。选择：互联网/微服务/需要精细 SQL 优化 → MyBatis；传统企业应用/标准 CRUD/较少自定义查询 → Spring Data JPA（Hibernate）。国内互联网用 MyBatis 的比例远超 Hibernate。', 'medium');

INSERT INTO t_extended_knowledge (solution_id, type_code, sort_order, title, description, payload) VALUES
(46, 'RELATED_PROBLEM', 1, '代理模式：JDK 动态代理 vs CGLIB', 'MyBatis Mapper 接口的代理是 JDK 动态代理的经典应用。MapperProxy 实现了 InvocationHandler 接口。', '{"problemId": 60}'),
(46, 'JDK_SOURCE', 2, 'MapperProxy.invoke 源码', 'MapperProxy 实现了 InvocationHandler，invoke 方法判断方法类型：Object 类方法直接执行、default 方法通过 MethodHandle 执行、其他方法封装为 MapperMethod 调用 execute。', '{"classPath": "org.apache.ibatis.binding.MapperProxy"}'),
(46, 'RELATED_CONCEPT', 3, 'OGNL 表达式引擎', 'OGNL（Object-Graph Navigation Language）是 MyBatis 动态 SQL 的表达式引擎。${} 中的变量替换、<if test="..."> 中的条件判断都由 OGNL 完成。', '{"concept": "OGNL"}'),
(46, 'REAL_WORLD', 4, 'MyBatis 拦截器实现数据脱敏', '通过拦截 ResultSetHandler.handleResultSets 方法，在查询结果返回前对敏感字段（手机号/身份证/银行卡）进行脱敏处理。配合自定义 @Sensitive 注解可灵活控制。', '{"scenario": "Data-Desensitization"}'),
(46, 'RELATED_CONCEPT', 5, 'JDBC 到 MyBatis 的演进', 'JDBC（手动连接+Statement+ResultSet）→ Spring JdbcTemplate（模板方法简化样板代码）→ MyBatis（SQL 与代码分离、动态 SQL、对象映射）→ MyBatis-Plus（自动 CRUD）。理解演进路径有助于理解 MyBatis 的价值。', '{"concept": "JDBC-Evolution"}');


-- ============================================================
-- 题目 46: Spring 事务传播行为与失效场景 (solution_id=47)
-- ============================================================

INSERT INTO t_key_point (solution_id, sort_order, title, brief, weight) VALUES
(47, 1, '七种传播行为', 'REQUIRED（默认）：有则加入，无则新建。REQUIRES_NEW：总是新建事务，挂起当前事务。NESTED：嵌套事务，savepoint 实现。SUPPORTS：有则加入，无则非事务运行。NOT_SUPPORTED：非事务运行，挂起当前事务。NEVER：非事务运行，有事务则抛异常。MANDATORY：必须事务，无事务则抛异常。最常用的：REQUIRED（默认）、REQUIRES_NEW（独立事务）、NESTED（嵌套回滚）。', 'P0'),
(47, 2, '事务失效的六大经典场景', '1. 非 public 方法（AOP 无法代理 private/protected）。2. 同类方法内部调用（this.method，绕过代理）。3. 异常被 catch 未抛出（事务只对 RuntimeException 和 Error 回滚）。4. rollbackFor 设置错误（检查异常默认不回滚，需显式配置）。5. 数据库引擎不支持事务（MyISAM）。6. 多线程（新线程不在原事务上下文中）。', 'P0'),
(47, 3, 'REQUIRED vs REQUIRES_NEW 的区别', 'REQUIRED：加入当前事务，一起提交或回滚。REQUIRES_NEW：暂停当前事务，新建独立事务执行，提交/回滚互不影响。典型场景：记录操作日志（日志事务应独立，即使业务回滚日志也应保留）。实现：TransactionManager 将当前事务挂起，创建新连接和新事务，执行完成后恢复原事务。', 'P0'),
(47, 4, '事务隔离级别在 Spring 中的使用', '@Transactional(isolation = Isolation.READ_COMMITTED) 可覆盖数据库默认隔离级别。但通常不需要修改（数据库默认 RC/RR 已满足需求）。不推荐提升到 SERIALIZABLE（性能极差）。', 'P1'),
(47, 5, '编程式事务 vs 声明式事务', '声明式事务（@Transactional）：注解驱动，AOP 实现，开发效率高但不够灵活（方法内无法精细控制回滚范围）。编程式事务（TransactionTemplate / PlatformTransactionManager）：代码中手动控制事务边界、提交、回滚，更灵活但侵入业务代码。复杂业务场景（如部分操作回滚、部分不回滚）适合编程式事务。', 'P1'),
(47, 6, 'Spring 事务管理器的架构', 'PlatformTransactionManager 是核心接口，不同数据访问技术有不同实现：DataSourceTransactionManager（JDBC/MyBatis）、JpaTransactionManager（JPA）、JtaTransactionManager（分布式事务 JTA）。getTransaction 开启事务，commit/rollback 提交/回滚。', 'P2');

INSERT INTO t_follow_up (solution_id, parent_id, depth, sort_order, trigger_context, question, hint, reference_answer, difficulty) VALUES
(47, NULL, 1, 1, '@Transactional 注解放在类上和方法上有什么区别？', '注解位置', '优先级和作用范围', '@Transactional 放在类上：所有 public 方法都应用该事务配置（默认行为）。放在方法上：仅该方法应用事务配置，且方法级配置覆盖类级配置（就近原则）。最佳实践：类上加 @Transactional(readOnly = true)，写方法上单独加 @Transactional（无 readOnly），减少重复配置。', 'easy'),
(47, NULL, 1, 2, '为什么说 @Transactional 的"同类调用失效"是个坑？怎么解决？', '常见面试题', 'AOP 代理绕过', 'Spring 事务的本质是 AOP 代理。同类中 this.methodB() 调用的是目标对象的 methodB，不是代理对象的 methodB，外层的事务增强不会被触发。解决方案：1. 将方法 B 拆分到另一个 Bean 中，通过 @Autowired 注入调用。2. 通过 AopContext.currentProxy() 获取代理对象再调用（需 @EnableAspectJAutoProxy(exposeProxy = true)）。3. 使用编程式事务（注入 TransactionTemplate）。三种方式中推荐第 1 种（最清晰）。', 'medium'),
(47, NULL, 1, 3, 'REQUIRES_NEW 在什么场景下使用？', '传播行为实战', '独立事务、日志记录', '典型场景：1. 操作日志记录（日志必须落盘，不受业务回滚影响）。2. 发送消息通知（消息发送不应因业务回滚而撤销）。3. 积分/优惠券发放（营销活动记录独立于订单）。4. 审计记录。实现要求：REQUIRES_NEW 需要一个新的数据库连接（因为当前连接的事务被挂起），因此会额外消耗数据库连接池资源。', 'medium'),
(47, NULL, 1, 4, 'Spring 事务和数据库事务是什么关系？', '事务的本质', 'Spring 事务依赖于数据库事务', 'Spring 事务是对数据库事务的封装和管理。最终事务的 ACID 由数据库保证（InnoDB 的 redo/undo + 锁）。Spring 负责：1. 事务边界的控制（何时开启/提交/回滚）。2. 传播行为的协调（新事务、嵌套事务、挂起恢复）。3. 线程绑定（通过 ThreadLocal 将 Connection 绑定到当前线程，确保同一事务中多个 DAO 操作共用同一连接）。Spring 不保证分布式事务的 ACID（需要 JTA / Seata）。', 'medium');

INSERT INTO t_extended_knowledge (solution_id, type_code, sort_order, title, description, payload) VALUES
(47, 'RELATED_PROBLEM', 1, 'Spring AOP 原理与动态代理', '@Transactional 通过 AOP 实现，理解 AOP 代理机制才能理解事务失效的原因。', '{"problemId": 42}'),
(47, 'JDK_SOURCE', 2, 'TransactionInterceptor.invoke 源码', 'TransactionInterceptor 继承了 TransactionAspectSupport，invoke 方法中获取 TransactionAttribute，调用 TransactionManager.getTransaction 开启事务。', '{"classPath": "org.springframework.transaction.interceptor.TransactionInterceptor"}'),
(47, 'RELATED_PROBLEM', 3, 'MySQL 事务隔离级别与并发问题', 'Spring @Transactional 的 isolation 属性最终映射到数据库事务隔离级别，理解数据库事务是基础。', '{"problemId": 32}'),
(47, 'REAL_WORLD', 4, 'Seata：分布式事务解决方案', 'Seata AT 模式：通过 UNDO_LOG 表记录数据变化的前镜像和后镜像，在事务回滚时生成反向 SQL 恢复数据。比 XA 二阶段提交性能更好，是目前主流的微服务分布式事务方案。', '{"scenario": "Seata-Distributed-Transaction"}'),
(47, 'RELATED_CONCEPT', 5, '声明式事务 vs 编程式事务的选择', 'Spring 创始人 Rod Johnson 在《Expert One-on-One J2EE》中建议："对 95% 的场景使用声明式事务，剩下 5% 的复杂场景使用编程式事务。" TransactionTemplate 是编程式事务的推荐方式。', '{"concept": "Programmatic-Transaction"}');


-- ============================================================
-- 题目 47: Bean 的完整生命周期与后置处理器 (solution_id=48)
-- ============================================================

INSERT INTO t_key_point (solution_id, sort_order, title, brief, weight) VALUES
(48, 1, 'Bean 生命周期的 11 个主要步骤', '1. 实例化（Instantiation：反射调用构造器）。2. 属性填充（Populate：@Autowired 注入）。3. BeanNameAware.setBeanName。4. BeanFactoryAware.setBeanFactory。5. ApplicationContextAware.setApplicationContext。6. BeanPostProcessor.postProcessBeforeInitialization。7. @PostConstruct。8. InitializingBean.afterPropertiesSet。9. 自定义 init-method。10. BeanPostProcessor.postProcessAfterInitialization（AOP 代理在此生成）。11. 容器关闭 → @PreDestroy → DisposableBean.destroy → 自定义 destroy-method。', 'P0'),
(48, 2, 'BeanPostProcessor：Spring 最强大的扩展点', 'BeanPostProcessor 有两个方法：postProcessBeforeInitialization（初始化前）和 postProcessAfterInitialization（初始化后）。所有 Bean 初始化前后都会经过所有 BeanPostProcessor。典型应用：AutowiredAnnotationBeanPostProcessor（@Autowired 注入）、CommonAnnotationBeanPostProcessor（@PostConstruct/@PreDestroy）、AbstractAutoProxyCreator（AOP 代理创建）。', 'P0'),
(48, 3, 'Aware 系列接口的作用', 'Aware 接口让 Bean 获得 Spring 容器的"感知"能力：BeanNameAware（获取 Bean 名）、BeanFactoryAware（获取 BeanFactory）、ApplicationContextAware（获取 ApplicationContext）、EnvironmentAware（获取 Environment 配置）。实现了 Aware 接口的 Bean 在初始化阶段会收到对应容器的回调。', 'P1'),
(48, 4, '初始化的三种方式与执行顺序', '1. @PostConstruct（JSR-250 注解，优先）。2. InitializingBean.afterPropertiesSet（接口回调）。3. @Bean(initMethod="xxx") 或 XML init-method 属性。顺序：@PostConstruct → InitializingBean → 自定义 init-method。销毁顺序同理：@PreDestroy → DisposableBean → 自定义 destroy-method。', 'P1'),
(48, 5, 'FactoryBean：特殊的 Bean 工厂', 'FactoryBean 接口：getObject() 返回实际 Bean 实例，getObjectType() 返回类型。从容器获取 FactoryBean 名称时，返回的是 getObject() 的结果而非 FactoryBean 本身（要获取 FactoryBean 需 &beanName）。典型应用：MyBatis 的 SqlSessionFactoryBean、Feign 的 FeignClientFactoryBean。', 'P1'),
(48, 6, '循环依赖在生命周期中的处理时机', '三级缓存解决循环依赖的关键时机：实例化后（调用构造器后），Bean 会被放入 singletonFactories（三级缓存），此时属性尚未填充。后续在 populateBean 阶段依赖其他 Bean 时，可以从三级缓存获取到早期引用。这是构造器注入循环依赖无法解决的原因（构造器调用时 Bean 还没进缓存）。', 'P2');

INSERT INTO t_follow_up (solution_id, parent_id, depth, sort_order, trigger_context, question, hint, reference_answer, difficulty) VALUES
(48, NULL, 1, 1, 'BeanPostProcessor 和 BeanFactoryPostProcessor 有什么区别？', '两个后置处理器', '作用时机和处理对象不同', 'BeanFactoryPostProcessor：在 Bean 实例化之前执行，处理 BeanDefinition（修改 Bean 的元数据定义）。如 PropertySourcesPlaceholderConfigurer 替换 ${} 占位符。BeanPostProcessor：在 Bean 实例化之后、初始化前后执行，处理 Bean 实例。如 AOP 代理创建、@Autowired 注入。先 BeanFactoryPostProcessor 处理定义 → 再实例化 → 再 BeanPostProcessor 处理实例。', 'medium'),
(48, NULL, 1, 2, 'Spring 容器的 refresh() 方法做了哪些事？', '容器启动核心', '13 个步骤', 'AbstractApplicationContext.refresh() 是容器初始化的核心方法（约 13 步）：1. prepareRefresh（准备）。2. obtainFreshBeanFactory（获取 BeanFactory）。3. prepareBeanFactory（设置 ClassLoader）。4. postProcessBeanFactory（扩展点）。5. invokeBeanFactoryPostProcessors（执行 BeanFactoryPostProcessor）。6. registerBeanPostProcessors（注册 BeanPostProcessor）。7. initMessageSource。8. initApplicationEventMulticaster。9. onRefresh（子类扩展，如 Spring Boot 的 WebServer 启动）。10. registerListeners。11. finishBeanFactoryInitialization（实例化所有 singleton Bean）。12. finishRefresh。13. 发布 ContextRefreshedEvent。', 'hard'),
(48, NULL, 1, 3, '如果一个 Bean 同时实现了 InitializingBean 和 @PostConstruct，谁先执行？', '初始化顺序', '@PostConstruct 优先', '@PostConstruct 先执行（被 CommonAnnotationBeanPostProcessor 在 postProcessBeforeInitialization 中调用），然后是 InitializingBean.afterPropertiesSet（在 invokeInitMethods 中调用），最后是自定义 init-method。原因：@PostConstruct 是 BeanPostProcessor.beforeInitialization 的一部分，而 InitializingBean 和 init-method 在 initializeBean 方法中执行。', 'medium'),
(48, NULL, 1, 4, 'prototype 作用域的 Bean 生命周期和 singleton 有什么不同？', '不同 Scope 的生命周期', '容器不管理 prototype 的完整生命周期', 'Prototype Bean：1. 每次 getBean 都创建新实例。2. 容器只负责实例化 + 属性填充 + 初始化，不管理销毁（容器关闭不调 destroy）。3. 不会放入 singletonObjects 缓存。4. 不会触发 @PreDestroy 和 DisposableBean.destroy。原因：prototype 实例可能被多个地方持有，容器无法确定何时销毁。如果 prototype Bean 需要销毁回调，需业务代码手动调用。', 'medium');

INSERT INTO t_extended_knowledge (solution_id, type_code, sort_order, title, description, payload) VALUES
(48, 'RELATED_PROBLEM', 1, 'Spring IOC 容器与依赖注入原理', 'Bean 生命周期在 IOC 容器中完成，理解 IOC 容器是理解生命周期的前提。', '{"problemId": 41}'),
(48, 'RELATED_PROBLEM', 2, 'Spring 循环依赖与三级缓存详解', '循环依赖的解决利用了生命周期中的三级缓存机制，两者内容互补。', '{"problemId": 50}'),
(48, 'JDK_SOURCE', 3, 'AbstractAutowireCapableBeanFactory.doCreateBean 源码', 'doCreateBean 是 Bean 创建的核心方法：createBeanInstance（实例化）→ populateBean（属性填充）→ initializeBean（初始化，包含 Aware/PostProcessor/initMethod）。约 200 行。', '{"classPath": "org.springframework.beans.factory.support.AbstractAutowireCapableBeanFactory", "keyMethod": "doCreateBean()"}'),
(48, 'RELATED_CONCEPT', 4, 'Spring 扩展点全景', 'Spring 提供了 7+ 个关键扩展点：BeanFactoryPostProcessor、BeanPostProcessor、Aware、InitializingBean、FactoryBean、SmartInitializingSingleton、ApplicationListener。理解这些扩展点是进阶 Spring 的必经之路。', '{"concept": "Spring-ExtensionPoints"}'),
(48, 'REAL_WORLD', 5, '利用 BeanPostProcessor 实现自定义注解', '通过自定义 BeanPostProcessor，在 postProcessBeforeInitialization 中扫描 Bean 的方法/字段，对有特定注解的目标做增强（如参数校验、依赖注入、远程调用代理）。这是很多框架（Dubbo、Feign）的底层实现方式。', '{"scenario": "Custom-Annotation"}');


-- ============================================================
-- 题目 48: Spring 中用到的设计模式 (solution_id=49)
-- ============================================================

INSERT INTO t_key_point (solution_id, sort_order, title, brief, weight) VALUES
(49, 1, '工厂方法模式', 'BeanFactory 和 ApplicationContext 是工厂模式的实现。createBean() 方法封装了 Bean 的创建逻辑。但 Spring 中的 BeanFactory 比 GOF 工厂模式更复杂：它管理整个 Bean 生命周期、作用域、依赖注入。', 'P0'),
(49, 2, '单例模式', 'Spring 的 singleton Bean 默认是容器内单例（非 GOF 的全局单例）。通过 singletonObjects（ConcurrentHashMap）缓存实现。与经典单例的区别：Spring 的单例是按容器隔离的（同一 Class 可有不同"单例"实例在不同容器中）。', 'P0'),
(49, 3, '代理模式', 'AOP 的核心机制。JDK 动态代理（基于接口）和 CGLIB 代理（基于继承）。TransactionInterceptor、CacheInterceptor 等通过代理织入增强逻辑。代理模式让 Spring AOP 在不修改目标类的情况下添加横切关注点。', 'P0'),
(49, 4, '模板方法模式', 'JdbcTemplate、RestTemplate、TransactionTemplate、RedisTemplate 等都用了模板方法。父类定义算法骨架（获取连接 → 执行 → 释放连接），子类/回调实现变化步骤（具体的 SQL/Redis 操作）。减少重复代码，统一资源管理（连接获取/释放）。', 'P0'),
(49, 5, '观察者模式', 'Spring 事件机制：ApplicationEventPublisher 发布事件，@EventListener 或 ApplicationListener 监听事件。ApplicationContext 内置了事件多播器。典型场景：注册成功后发邮件（监听注册事件）、订单完成后发消息。Spring Boot 的 ApplicationStartedEvent、ApplicationReadyEvent 也是观察者模式。', 'P1'),
(49, 6, '适配器模式', 'HandlerAdapter 将不同类型的 Handler（Controller、HttpRequestHandler、Servlet）适配为统一的调用方式。还有 AdvisorAdapter 将不同类型的 Advice 适配为统一的拦截器。适配器模式让 Spring MVC 支持多种 Handler 类型。', 'P1'),
(49, 7, '策略模式', '资源加载（ResourceLoader）根据路径前缀（classpath:/file:/http:）选择不同的资源加载策略。还有 InstantiationStrategy（Bean 实例化策略，Simple vs CGLIB）。策略模式让 Spring 在不同上下文选择不同实现。', 'P2');

INSERT INTO t_follow_up (solution_id, parent_id, depth, sort_order, trigger_context, question, hint, reference_answer, difficulty) VALUES
(49, NULL, 1, 1, 'Spring 中的单例模式为什么说是"伪单例"？', 'Spring 单例 vs GOF 单例', '容器级别 vs JVM 级别', 'GOF 单例模式：一个 ClassLoader 中只有一个实例（静态变量）。Spring 单例：一个 ApplicationContext 中只有一个实例。如果同一个 JVM 中启动了两个 ApplicationContext，同一个类会在每个容器中各有一个"单例"。所以 Spring 的单例是"容器级别的单例"，不是 JVM 全局单例。严格来说，Spring 的 singleton 是一种"注册表模式"（Registry）——用 Map 维护的缓存。', 'medium'),
(49, NULL, 1, 2, '除了你提到的这些，Spring 还用了哪些设计模式？', '拓展设计模式', '装饰器、责任链、建造者', '装饰器模式：BeanDefinitionDecorator、ServerHttpRequestDecorator（包装请求增强功能）。责任链模式：HandlerInterceptor 链、Filter 链。建造者模式：HttpSecurity（Spring Security 的链式配置）、CacheManager 的 Builder。解释器模式：SpEL（Spring Expression Language）表达式解析。访问者模式：PropertySourcesPlaceholderConfigurer 的访问。一个人不可能全知道，面试官考察的是你对模式的敏感度。', 'hard'),
(49, NULL, 1, 3, 'JdbcTemplate 用了什么设计模式？为什么不用线程池？', '模板方法 + 回调', '连接池不等于线程池', 'JdbcTemplate 用模板方法模式：execute 方法是骨架（获取连接 → 创建 Statement → 执行 → 处理结果 → 关闭资源），用户传入的回调（PreparedStatementCallback/ResultSetExtractor）实现具体逻辑。关于线程池：JdbcTemplate 本身不需要线程池（它是同步执行），但数据库连接通过 DataSource 连接池（HikariCP/Druid）管理，连接池和线程池是不同层面的复用机制。', 'medium'),
(49, NULL, 1, 4, 'Spring 的事件机制是同步还是异步？', '事件处理', '默认同步，可配异步', '默认同步：发布事件后，所有监听器在同一线程中依次执行，发布者等待所有监听器执行完毕。如果监听器中有耗时操作（发邮件、调用第三方服务），会阻塞主流程。改为异步：使用 @Async + @EventListener，或通过 ApplicationEventMulticaster 设置 TaskExecutor。但异步事件不能用于需要事务回滚的场景（事件处理失败不会回滚发布者的操作）。', 'medium');

INSERT INTO t_extended_knowledge (solution_id, type_code, sort_order, title, description, payload) VALUES
(49, 'RELATED_PROBLEM', 1, 'Spring AOP 原理与动态代理', 'AOP 是代理模式在 Spring 中的核心应用。', '{"problemId": 42}'),
(49, 'RELATED_PROBLEM', 2, '单例模式的 5 种实现方式', 'Spring 的单例实现与经典设计模式中的单例对比理解。', '{"problemId": 59}'),
(49, 'RELATED_PROBLEM', 3, '代理模式：JDK 动态代理 vs CGLIB', 'Spring AOP 的两种代理对应设计模式中的两种代理实现。', '{"problemId": 60}'),
(49, 'RELATED_PROBLEM', 4, '策略模式与工厂模式的配合', 'Spring 中资源加载策略（策略模式）+ BeanFactory（工厂模式）的组合使用。', '{"problemId": 61}'),
(49, 'RELATED_CONCEPT', 5, 'GOF 23 种设计模式在 Spring 中的映射', 'Spring 几乎是 GOF 设计模式的活教材。理解 Spring 中的模式应用是面试中"设计模式落地"的最佳素材。', '{"concept": "GOF-in-Spring"}');


-- ============================================================
-- 题目 49: Spring Cloud 微服务核心组件 (solution_id=50)
-- ============================================================

INSERT INTO t_key_point (solution_id, sort_order, title, brief, weight) VALUES
(50, 1, '五大核心组件', '1. 注册中心（Nacos/Eureka/Consul）：服务注册与发现，健康检查。2. 配置中心（Nacos Config/Apollo）：配置集中管理，动态刷新。3. 网关（Gateway/Zuul）：路由、过滤、限流、鉴权。4. 远程调用（Feign + LoadBalancer）：声明式 HTTP 客户端 + 负载均衡。5. 熔断降级（Sentinel/Resilience4j）：流量控制、熔断降级、系统保护。', 'P0'),
(50, 2, '服务注册与发现流程', 'Provider 启动 → 向注册中心注册（register）→ 定时心跳续约（renew）→ Consumer 从注册中心获取服务列表（fetch）→ 订阅服务变更通知（subscribe）→ 调用 Provider（通过 Feign + Ribbon/LoadBalancer 负载均衡选择实例）。注册中心需保证 CAP（Eureka=AP，Nacos=CP+AP 可切换，Consul=CP）。', 'P0'),
(50, 3, 'Gateway 网关的核心功能', '1. 路由转发：根据请求路径匹配路由规则分发到微服务。2. 过滤器链：认证鉴权（JWT 校验）、日志、跨域、参数校验。3. 限流：基于令牌桶/漏桶的 RequestRateLimiter。4. 负载均衡：内置 LoadBalancer。5. 熔断降级：集成 Resilience4j/Sentinel。Gateway 基于 WebFlux 和 Netty，性能高于 Zuul 1.x（Zuul 2.x 也用 Netty）。', 'P1'),
(50, 4, 'Feign 的声明式调用原理', '@FeignClient 注解的接口在启动时由 FeignClientFactoryBean 创建 JDK 动态代理。方法调用时：1. 解析方法上的 @RequestMapping。2. 从 LoadBalancer 获取目标服务实例 URL。3. 通过 HTTP 客户端（默认 HttpURLConnection，推荐用 OkHttp/HttpClient）发送请求。4. 将响应反序列化为返回类型。OpenFeign 还支持拦截器（RequestInterceptor）、编解码器（Encoder/Decoder）、重试机制。', 'P1'),
(50, 5, 'Sentinel 的流量控制与熔断', 'Sentinel 有三大核心：1. 流量控制（Flow Control）：QPS/并发线程数限流、流控模式（直接/关联/链路）、流控效果（快速失败/Warm Up/排队等待）。2. 熔断降级（Circuit Breaking）：慢调用比例、异常比例、异常数触发熔断。3. 系统自适应保护：CPU 使用率、Load、RT、QPS 自适应限制。相比 Hystrix：Sentinel 支持更细粒度的流量控制和规则动态配置。', 'P1'),
(50, 6, 'Nacos vs Eureka vs Consul vs Zookeeper 对比', 'Nacos：阿里开源，AP+CP 可切换，功能最全（注册+配置一站式），国内主流。Eureka：Netflix，AP，只做注册中心，2.0 已停更。Consul：HashiCorp，CP，健康检查强，社区一般。Zookeeper：CP，强一致性，但不适合注册中心（所有节点都宕机/网络分区时不可用）。选型：国内首选 Nacos（功能全、社区活跃）。', 'P2');

INSERT INTO t_follow_up (solution_id, parent_id, depth, sort_order, trigger_context, question, hint, reference_answer, difficulty) VALUES
(50, NULL, 1, 1, 'Nacos 的 AP 模式和 CP 模式有什么区别？如何选择？', 'Nacos 的 CAP', '注册中心用 AP，配置中心用 CP', 'AP 模式（默认）：应用所有节点都可以注册和查询服务，即使有部分节点挂了也不影响可用。少数节点不可用时可能有短暂的不一致。适合服务发现（可用性 > 一致性）。CP 模式：所有写操作需半数以上节点确认（Raft 协议），节点挂了可能无法注册和查询。适合配置管理（一致性 > 可用性）。Nacos 服务发现默认 AP，配置管理强制 CP。这样设计是合理的：配置错了影响大需强一致，服务发现短暂不一致影响小。', 'medium'),
(50, NULL, 1, 2, '微服务间如何传递认证信息（如登录用户）？', '微服务鉴权', 'JWT + Feign 拦截器', '方案：1. 网关层校验 JWT Token，解析用户信息 → 放入 HTTP Header 中转发给下游微服务。2. 每个微服务从 Header 获取用户信息，无需再次解析 JWT（信任网关）。3. 透传：使用 Feign RequestInterceptor 自动将当前请求的 Header 透传到后续的远程调用。4. 分布式 Session（Redis）存储用户信息（key=token, value=userInfo），微服务直接查 Redis。推荐：网关鉴权 + Header 透传，避免每个微服务都解析 JWT。', 'medium'),
(50, NULL, 1, 3, 'Sentinel 和 Hystrix 有什么区别？', '熔断框架对比', 'Sentinel 功能更全', '1. 现状：Hystrix 已停更（进入维护模式），Sentinel 是阿里开源的主力替代。2. 功能：Sentinel 支持流量控制（QPS/并发线程数）、熔断降级、热点参数限流、系统自适应保护；Hystrix 主要做熔断降级，限流功能弱。3. 控制台：Sentinel 提供实时监控和控制台，规则可动态修改；Hystrix 的 Dashboard 功能有限。4. 线程隔离：Hystrix 默认线程池隔离（每个 Command 独立线程池）；Sentinel 默认信号量隔离（线程资源省但阻塞 IO 可能影响）。', 'medium'),
(50, NULL, 1, 4, 'Spring Cloud Alibaba 和 Spring Cloud Netflix 有什么区别？', '技术栈选型', '阿里的阿里系 vs Netflix 网飞系', 'Spring Cloud Netflix（Eureka + Hystrix + Zuul + Ribbon）：Netflix 开发，已大部分停更或维护模式。Spring Cloud Alibaba（Nacos + Sentinel + Seata + RocketMQ）：阿里开源，持续维护，功能更完善。Nacos = Eureka + Config，Sentinel > Hystrix，Gateway 替代 Zuul。国内项目强烈推荐 Spring Cloud Alibaba（社区活跃、中文文档、功能全面）。Spring Cloud 官方也已经弱化 Netflix 组件。', 'easy');

INSERT INTO t_extended_knowledge (solution_id, type_code, sort_order, title, description, payload) VALUES
(50, 'RELATED_CONCEPT', 1, '服务网格（Service Mesh）vs Spring Cloud', 'Service Mesh（如 Istio）将服务治理能力下沉到 Sidecar 代理中（边车模式），应用无需引入 Spring Cloud 依赖，更解耦但运维复杂度更高。Spring Cloud 是 Java 微服务的事实标准，侵入式但使用简单。', '{"concept": "Service-Mesh"}'),
(50, 'REAL_WORLD', 2, 'Spring Cloud Gateway 的路由限流实现', 'Gateway 内置 RequestRateLimiter 过滤器，默认基于 Redis 实现令牌桶限流。需要引入 spring-boot-starter-data-redis-reactive，配置 key-resolver 和速率。', '{"scenario": "Gateway-RateLimiter"}'),
(50, 'RELATED_CONCEPT', 3, '分布式事务 Seata', '微服务架构中跨服务的事务协调。Seata 提供 AT/TCC/Saga/XA 四种模式，AT 模式最常用（自动生成回滚 SQL）。', '{"concept": "Seata"}'),
(50, 'REAL_WORLD', 4, 'SkyWalking：微服务链路追踪', 'SkyWalking 通过 Java Agent 在类加载时对 Spring MVC、Feign、MyBatis 等进行字节码增强，自动采集调用链路。属于 APM（应用性能管理）工具，是微服务排障的必备设施。', '{"scenario": "SkyWalking"}'),
(50, 'RELATED_CONCEPT', 5, '容器化与 K8s 对 Spring Cloud 的影响', 'K8s 内置了服务发现（Service）和负载均衡（kube-proxy），部分功能与 Spring Cloud 重叠。但 Spring Cloud 提供了更丰富的微服务治理能力（配置中心、熔断、网关等）。两者互补而非替代。', '{"concept": "K8s-vs-SpringCloud"}');


-- ============================================================
-- 题目 50: Spring 循环依赖与三级缓存详解 (solution_id=51)
-- ============================================================

INSERT INTO t_key_point (solution_id, sort_order, title, brief, weight) VALUES
(51, 1, '三级缓存的定义与内容', '一级缓存 singletonObjects：存放完全创建好的 singleton Bean（成品）。二级缓存 earlySingletonObjects：存放早期引用（半成品，已实例化但未完成属性填充）。三级缓存 singletonFactories：存放 ObjectFactory（Lambda 表达式），可提前暴露 Bean 的引用。', 'P0'),
(51, 2, '三级缓存解决 Setter/字段注入循环依赖', 'A 和 B 循环依赖流程：1. A 实例化 → 把 A 的 ObjectFactory 放入三级缓存。2. A 属性填充，发现依赖 B。3. B 实例化 → B 属性填充，发现依赖 A → 从三级缓存获取 A 的 ObjectFactory → 调用 getObject() 获得 A 的早期引用 → 放入二级缓存同时从三级缓存移除。4. B 拿到 A 的早期引用后完成属性填充 → B 初始化完成 → 放入一级缓存。5. A 拿到完整 B 完成属性填充 → A 初始化完成 → 放入一级缓存。', 'P0'),
(51, 3, '构造器注入循环依赖无法解决', '原因：构造器注入发生在实例化阶段，此时 A 调用构造器需要 B 作为参数，但 B 也调用构造器需要 A 作为参数。两者连实例化都完成不了，A 的 ObjectFactory 还没放入三级缓存。所以构造器注入的循环依赖是"死锁"，Spring 抛 BeanCurrentlyInCreationException。解决方案：改为 Setter/字段注入，或重新设计消除循环依赖。', 'P0'),
(51, 4, '为什么需要三级缓存？二级不够吗？', '三级缓存是为了解决 AOP 代理的问题。如果 A 需要 AOP 代理，getObject() 提前判断是否需要创建代理对象。如果只用两级缓存，在二级缓存中放入的就是原始对象，后续 B 持有的 A 就是原始对象而非代理对象。三级缓存的 ObjectFactory 允许"延迟决定"：在真正需要注入时（getObject 被调用时），根据是否需要代理来返回原始对象或代理对象。', 'P1'),
(51, 5, '原型作用域的循环依赖', 'Prototype Bean 的循环依赖 Spring 无法解决：prototype Bean 不经过三级缓存（每次 getBean 创建新实例，没有缓存），循环依赖时创建链无限循环。Spring 对此无能为力，只能抛异常。最佳实践：避免 prototype Bean 之间的循环依赖。', 'P1'),
(51, 6, '@Lazy 解决构造器循环依赖', '@Lazy 注解可以让构造器参数变成延迟加载的代理对象：A 依赖 B → B 的参数标记为 @Lazy → Spring 注入一个 B 的代理对象（CGLIB），A 构造器执行成功 → 等 B 真正使用时才去实例化 B。这是一种变通的解决方式，本质是打破了"构造时必须传完整对象"的约束。', 'P2');

INSERT INTO t_follow_up (solution_id, parent_id, depth, sort_order, trigger_context, question, hint, reference_answer, difficulty) VALUES
(51, NULL, 1, 1, '三级缓存的 ObjectFactory 存储的是什么？为什么是 Lambda？', 'ObjectFactory 的实现', '延迟执行 + 动态判断', 'ObjectFactory 存储的是一个 getEarlyBeanReference 的 Lambda 表达式：() -> getEarlyBeanReference(beanName, mbd, bean)。它做两件事：1. 如果有 AOP 切面需要代理，创建代理对象并返回。2. 如果不需要代理，直接返回原始对象。使用 Lambda（函数式接口）是为了延迟执行：放入三级缓存时只放一个工厂引用，不立即执行，等到真正需要注入时才调用 getObject()。这避免了不必要的代理创建。', 'hard'),
(51, NULL, 1, 2, 'Spring 中为什么需要二级缓存？直接用三级不也行吗？', '二级缓存的必要性', '性能优化 + 保证单例', '二级缓存的作用：1. 保证单例：A 被 B 注入后，如果 C 也需要 A，直接从二级缓存拿同一个早期引用（避免每次调用 getObject 返回不同实例）。2. 性能优化：ObjectFactory.getObject() 可能涉及 AOP 代理创建（expensive）。二级缓存使每个 Bean 最多调用一次 getObject。为什么用之后从三级缓存移除？因为三级缓存的 ObjectFactory 已经"消费"了，不需要了。', 'hard'),
(51, NULL, 1, 3, '如何在项目中避免循环依赖？', '设计层面解决', '重构比依赖机制更重要', '1. 重新审视设计：A 和 B 互相依赖说明职责划分有问题，考虑提取公共逻辑到第三个 Bean C。2. 使用 @Lazy 注解（延迟注入，治标不治本）。3. 使用 Setter/字段注入替代构造器注入（让 Spring 帮你解决，但也治标）。4. 使用 ApplicationContext.getBean() 从容器中拉取（违背 IOC 思想，不推荐）。5. 引入事件机制：A 依赖 B 的场景改用事件解耦（A 发布事件，B 监听事件）。最佳实践：从设计层面消除循环依赖，而不是依赖 Spring 的三级缓存机制。', 'medium'),
(51, NULL, 1, 4, 'Spring 能解决三个 Bean 之间的循环依赖吗？A→B→C→A？', '多 Bean 循环依赖', '可以，原理相同', '可以。不管几个 Bean 的循环依赖，Spring 的处理逻辑一致：1. 每个 Bean 实例化后立即暴露到三级缓存。2. 依赖链上任何一个 Bean 在属性填充时发现依赖的其他 Bean，从三级/二级/一级缓存中查找。3. 只要不全是构造器注入，所有 Bean 最终都能完成初始化。整个流程是递归的 doGetBean（getBean → createBean → populateBean → getBean 循环），但三级缓存机制保证了递归有出口（缓存命中了就不继续创建了）。', 'medium');

INSERT INTO t_extended_knowledge (solution_id, type_code, sort_order, title, description, payload) VALUES
(51, 'RELATED_PROBLEM', 1, 'Spring IOC 容器与依赖注入原理', '循环依赖在 IOC 容器的 Bean 创建过程中解决，理解 IOC 容器是理解三级缓存的前提。', '{"problemId": 41}'),
(51, 'RELATED_PROBLEM', 2, 'Bean 的完整生命周期与后置处理器', '三级缓存在生命周期的实例化与属性填充阶段发挥作用。', '{"problemId": 47}'),
(51, 'JDK_SOURCE', 3, 'DefaultSingletonBeanRegistry.getSingleton 源码', 'getSingleton 是三级缓存的核心方法：先查一级缓存 → 未找到且正在创建中则查二级 → 未找到则查三级（调用 ObjectFactory 并升级到二级）。约 50 行代码包含了整个缓存查询和升级逻辑。', '{"classPath": "org.springframework.beans.factory.support.DefaultSingletonBeanRegistry", "keyMethod": "getSingleton()"}'),
(51, 'RELATED_CONCEPT', 4, '循环依赖不是 Spring 的专利', 'Python 的依赖注入框架（如 injector）、.NET 的 DI 容器、前端的 Angular DI 都有解决循环依赖的机制（通常是 provider 工厂延迟注入）。理解 Spring 的解决方案后可迁移到其他框架。', '{"concept": "CircularDependency-Solution"}'),
(51, 'REAL_WORLD', 5, '循环依赖是设计坏味道', 'Martin Fowler 在《重构》中指出：循环依赖通常是"单一职责"没有划分好的信号。两个互相依赖的类往往需要抽取公共行为到第三个类。Spring 的三级缓存是为容错而设计的"安全网"，不应被视为"推荐做法"。', '{"scenario": "Code-Refactoring"}');

-- Batch 5 完成
SELECT 'Batch 5: 题目 41-50 (10道题) 补全完成' AS result;
