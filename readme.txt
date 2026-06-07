systemd --user 可以允许非特权用户用 systemd 管理服务

但是只有在 enable-linger 的时候，非特权的 systemd 才能在开机启动

否则当用户 logout 的时候，这些服务都会被停下来

我草，但是 crontab 有个 @reboot 功能可以在开机的时候执行一条命令

那我用 crontab 开机的时候 ssh 自己是不是就能把 systemd 的东西拉起来了
