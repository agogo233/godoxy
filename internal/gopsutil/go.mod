module github.com/shirou/gopsutil/v4

go 1.27

replace github.com/yusing/goutils => ../../goutils

require (
	github.com/ebitengine/purego v0.11.2
	github.com/google/go-cmp v0.7.0
	github.com/lufia/plan9stats v0.0.0-20260802145828-341c2f0c90b5
	github.com/power-devops/perfstat v0.0.0-20260916203055-22a1a467d9f0
	github.com/puzpuzpuz/xsync/v4 v4.5.0
	github.com/stretchr/testify v1.12.1
	github.com/tklauser/go-sysconf v0.4.0
	github.com/yusing/goutils v0.9.3
	github.com/yusufpapurcu/wmi v1.2.4
	golang.org/x/sys v0.49.0
)

require (
	github.com/go-ole/go-ole v1.3.0 // indirect
	github.com/tklauser/numcpus v0.12.0 // indirect
	go.yaml.in/yaml/v3 v3.0.5 // indirect
	golang.org/x/text v0.43.0 // indirect
)
