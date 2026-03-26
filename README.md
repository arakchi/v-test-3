
# https://github.com/devcontainers/images/pull/1403 An issue was encountered verifying workloads. For more information, run "dotnet workload update"
docker build -f ./Dockerfile --build-arg UID_ARG=$(id -u) -t build_image_8.0:uid .
docker run --rm -it -v $(pwd):/srv/workspace build_image_8.0:uid dotnet restore
docker run --rm -it -v $(pwd):/srv/workspace build_image_8.0:uid dotnet build
docker run --rm -it -v $(pwd):/srv/workspace build_image_8.0:uid dotnet test
docker run --rm -it -v $(pwd):/srv/workspace build_image_8.0:uid dotnet pack -c Release 


docker build -f ./Dockerfile -t build_image_8.0:test .
docker run --env HOME=$(docker inspect --format='{{.Config.WorkingDir}}' build_image_8.0:test) --user $(id -u) --rm -it -v $(pwd):$(docker inspect --format='{{.Config.WorkingDir}}' build_image_8.0:test) build_image_8.0:test dotnet restore
docker run --env HOME=$(docker inspect --format='{{.Config.WorkingDir}}' build_image_8.0:test) --user $(id -u) --rm -it -v $(pwd):$(docker inspect --format='{{.Config.WorkingDir}}' build_image_8.0:test) build_image_8.0:test dotnet build
docker run --env HOME=$(docker inspect --format='{{.Config.WorkingDir}}' build_image_8.0:test) --user $(id -u) --rm -it -v $(pwd):$(docker inspect --format='{{.Config.WorkingDir}}' build_image_8.0:test) build_image_8.0:test dotnet test
docker run --env HOME=$(docker inspect --format='{{.Config.WorkingDir}}' build_image_8.0:test) --user $(id -u) --rm -it -v $(pwd):$(docker inspect --format='{{.Config.WorkingDir}}' build_image_8.0:test) build_image_8.0:test dotnet pack -c Release