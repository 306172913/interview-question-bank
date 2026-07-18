package com.iqb.module.solution.entity;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;

import java.time.LocalDateTime;

@Data
@TableName("t_key_point")
public class KeyPoint {
    @TableId(type = IdType.AUTO)
    private Long id;
    private Long solutionId;
    private Integer sortOrder;
    private String title;
    private String brief;
    private String weight;

    @TableLogic
    private Integer isDeleted;

    @TableField(fill = FieldFill.INSERT)
    private LocalDateTime createTime;

    @TableField(fill = FieldFill.INSERT_UPDATE)
    private LocalDateTime updateTime;
}
