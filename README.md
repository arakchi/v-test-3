
# Description.
You can build the image with the default argument (e.g. `docker build -f ./Dockerfile -t build_image_8.0:v1 .`). However, in this case, you must ensure that the user who provides and owns the files that the image will work with has UID 1001 on the host system.

But two additioanl ways of building and running the container are assumed.
The goal of both approaches is to match the UID of the user who runs commands on the host system (and owns the files) with the user inside the container.

[The first one](#first-first-way). If the image is built on the same system and by the same user who will run it, you can set the UID_ARG argument to the UID of the current user. In this case, no extra steps are required to run commands, except binding the current directory (where the project files are located) to the container’s WORKDIR. By default, WORKDIR is the home directory of the user inside the container, but this can be changed during the build stage.

[The second one](#second-second-way). If the image was built on another system, or by a different user, or if UID_ARG was not set (and the current host user has a UID different from 1001), you should use the second approach. This method is more reliable and flexible. In this case, we explicitly set the UID of the user inside the container to match the host system. We also set the $HOME variable, because for a non-existing user inside the container it is not defined, and service files (such as .dotnet) cannot be created without it.

## First {#first-way}
```bash
docker build -f ./Dockerfile --build-arg UID_ARG=$(id -u) -t build_image_8.0:uid .
docker run --rm -it -v $(pwd):$(docker inspect --format='{{.Config.WorkingDir}}' build_image_8.0:uid) build_image_8.0:uid dotnet restore
docker run --rm -it -v $(pwd):$(docker inspect --format='{{.Config.WorkingDir}}' build_image_8.0:uid) build_image_8.0:uid dotnet build
docker run --rm -it -v $(pwd):$(docker inspect --format='{{.Config.WorkingDir}}' build_image_8.0:uid) build_image_8.0:uid dotnet test
docker run --rm -it -v $(pwd):$(docker inspect --format='{{.Config.WorkingDir}}' build_image_8.0:uid) build_image_8.0:uid dotnet pack -c Release 
```

## Second {#second-way}
```bash
docker build -f ./Dockerfile -t build_image_8.0:test .
docker run --env HOME=$(docker inspect --format='{{.Config.WorkingDir}}' build_image_8.0:test) --user $(id -u) --rm -it -v $(pwd):$(docker inspect --format='{{.Config.WorkingDir}}' build_image_8.0:test) build_image_8.0:test dotnet restore
docker run --env HOME=$(docker inspect --format='{{.Config.WorkingDir}}' build_image_8.0:test) --user $(id -u) --rm -it -v $(pwd):$(docker inspect --format='{{.Config.WorkingDir}}' build_image_8.0:test) build_image_8.0:test dotnet build
docker run --env HOME=$(docker inspect --format='{{.Config.WorkingDir}}' build_image_8.0:test) --user $(id -u) --rm -it -v $(pwd):$(docker inspect --format='{{.Config.WorkingDir}}' build_image_8.0:test) build_image_8.0:test dotnet test
docker run --env HOME=$(docker inspect --format='{{.Config.WorkingDir}}' build_image_8.0:test) --user $(id -u) --rm -it -v $(pwd):$(docker inspect --format='{{.Config.WorkingDir}}' build_image_8.0:test) build_image_8.0:test dotnet pack -c Release
```