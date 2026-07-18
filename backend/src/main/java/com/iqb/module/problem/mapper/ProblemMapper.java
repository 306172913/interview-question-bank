package com.iqb.module.problem.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.iqb.module.problem.entity.Problem;
import com.iqb.module.tag.entity.Tag;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;
import org.apache.ibatis.annotations.Update;

import java.util.List;

@Mapper
public interface ProblemMapper extends BaseMapper<Problem> {

    @Select("""
        <script>
        SELECT DISTINCT p.*,
               COUNT(DISTINCT s.id) AS solution_count
        FROM t_problem p
        LEFT JOIN t_solution s ON p.id = s.problem_id AND s.is_deleted = 0
        WHERE p.is_deleted = 0
          AND p.status = 'published'
          <if test='difficulty != null and difficulty != \"\"'>
            AND p.difficulty = #{difficulty}
          </if>
          <if test='keyword != null and keyword != \"\"'>
            AND MATCH(p.title, p.description) AGAINST(#{keyword} IN NATURAL LANGUAGE MODE)
          </if>
          <if test='tagId != null'>
            AND p.id IN (SELECT pt.problem_id FROM t_problem_tag pt WHERE pt.tag_id = #{tagId})
          </if>
        GROUP BY p.id
        <choose>
          <when test='sort == \"weight\"'>
            ORDER BY p.weight DESC, p.create_time DESC
          </when>
          <when test='sort == \"newest\"'>
            ORDER BY p.create_time DESC
          </when>
          <otherwise>
            ORDER BY p.weight DESC, p.view_count DESC
          </otherwise>
        </choose>
        </script>
        """)
    IPage<Problem> selectProblemPage(Page<Problem> page,
                                     @Param("difficulty") String difficulty,
                                     @Param("tagId") Long tagId,
                                     @Param("keyword") String keyword,
                                     @Param("sort") String sort);

    @Select("""
        <script>
        SELECT DISTINCT p.*,
               COUNT(DISTINCT s.id) AS solution_count
        FROM t_problem p
        LEFT JOIN t_solution s ON p.id = s.problem_id AND s.is_deleted = 0
        WHERE p.is_deleted = 0
          <if test='difficulty != null and difficulty != \"\"'>
            AND p.difficulty = #{difficulty}
          </if>
          <if test='keyword != null and keyword != \"\"'>
            AND MATCH(p.title, p.description) AGAINST(#{keyword} IN NATURAL LANGUAGE MODE)
          </if>
          <if test='tagId != null'>
            AND p.id IN (SELECT pt.problem_id FROM t_problem_tag pt WHERE pt.tag_id = #{tagId})
          </if>
        GROUP BY p.id
        <choose>
          <when test='sort == \"weight\"'>
            ORDER BY p.weight DESC, p.create_time DESC
          </when>
          <when test='sort == \"newest\"'>
            ORDER BY p.create_time DESC
          </when>
          <otherwise>
            ORDER BY p.weight DESC, p.view_count DESC
          </otherwise>
        </choose>
        </script>
        """)
    IPage<Problem> selectAdminProblemPage(Page<Problem> page,
                                          @Param("difficulty") String difficulty,
                                          @Param("tagId") Long tagId,
                                          @Param("keyword") String keyword,
                                          @Param("sort") String sort);

    @Select("""
        <script>
        SELECT t.*, pt.problem_id
        FROM t_tag t
        INNER JOIN t_problem_tag pt ON t.id = pt.tag_id
        WHERE pt.problem_id IN
        <foreach collection='problemIds' item='pid' open='(' separator=',' close=')'>
          #{pid}
        </foreach>
        AND t.is_deleted = 0
        ORDER BY t.sort_order
        </script>
        """)
    List<Tag> selectTagsByProblemIds(@Param("problemIds") List<Long> problemIds);

    @Select("""
        <script>
        SELECT t.*, pt.problem_id
        FROM t_tag t
        INNER JOIN t_problem_tag pt ON t.id = pt.tag_id
        WHERE pt.problem_id = #{problemId}
        AND t.is_deleted = 0
        ORDER BY t.sort_order
        </script>
        """)
    List<Tag> selectTagsByProblemId(@Param("problemId") Long problemId);

    @Select("""
        SELECT p.*
        FROM t_problem p
        WHERE p.is_deleted = 0 AND p.status = 'published'
        AND p.id < #{currentId}
        ORDER BY p.id DESC
        LIMIT 1
        """)
    Problem selectPrevProblem(@Param("currentId") Long currentId);

    @Select("""
        SELECT p.*
        FROM t_problem p
        WHERE p.is_deleted = 0 AND p.status = 'published'
        AND p.id > #{currentId}
        ORDER BY p.id ASC
        LIMIT 1
        """)
    Problem selectNextProblem(@Param("currentId") Long currentId);

    @Select("""
        <script>
        SELECT DISTINCT p.*,
               COUNT(DISTINCT s.id) AS solution_count
        FROM t_problem p
        LEFT JOIN t_solution s ON p.id = s.problem_id AND s.is_deleted = 0
        WHERE p.is_deleted = 0 AND p.status = 'published'
          AND MATCH(p.title, p.description) AGAINST(#{keyword} IN NATURAL LANGUAGE MODE)
        GROUP BY p.id
        ORDER BY p.weight DESC, p.view_count DESC
        </script>
        """)
    IPage<Problem> searchProblems(Page<Problem> page, @Param("keyword") String keyword);

    @Update("UPDATE t_problem SET view_count = view_count + 1 WHERE id = #{id}")
    int incrementViewCount(@Param("id") Long id);
}
