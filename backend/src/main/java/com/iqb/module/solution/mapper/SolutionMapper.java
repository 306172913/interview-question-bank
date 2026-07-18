package com.iqb.module.solution.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.iqb.module.solution.entity.Solution;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;

import java.util.List;

@Mapper
public interface SolutionMapper extends BaseMapper<Solution> {

    @Select("""
        SELECT * FROM t_solution
        WHERE problem_id = #{problemId} AND is_deleted = 0
        ORDER BY sort_order ASC
        """)
    List<Solution> selectByProblemId(@Param("problemId") Long problemId);
}
