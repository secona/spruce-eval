```sh
docker build -t spruce-eval .
docker run -it --rm --gpus all --cap-add=SYS_ADMIN -v "$PWD:/work" spruce-eval
```
