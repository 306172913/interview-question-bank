package com.iqb.module.tag.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.iqb.module.tag.entity.Tag;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;

import java.util.List;

@Mapper
public interface TagMapper extends BaseMapper<Tag> {

    @Select("""
        SELECT t.*, COUNT(pt.id) AS problem_count
        FROM t_tag t
        LEFT JOIN t_problem_tag pt ON t.id = pt.tag_id
        WHERE t.is_deleted = 0
          AND t.category = #{category}
        GROUP BY t.id
        ORDER BY t.sort_order
        """)
    List<Tag> selectByCategory(@Param("category") String category);

    @Select("""
        SELECT t.*, COUNT(pt.id) AS problem_count
        FROM t_tag t
        LEFT JOIN t_problem_tag pt ON t.id = pt.tag_id
        WHERE t.is_deleted = 0
        GROUP BY t.id
        ORDER BY t.sort_order
        """)
    List<Tag> selectAllWithProblemCount();
}
