from setuptools import setup, find_packages

setup(
    name="sui-grpc-python",
    version="1.0.0",
    description="Python gRPC client for Sui blockchain",
    author="Your Name",
    packages=find_packages(),
    install_requires=[
        "grpcio>=1.59.0",
        "grpcio-tools>=1.59.0",
        "protobuf>=4.24.4",
    ],
    python_requires=">=3.8",
    classifiers=[
        "Development Status :: 4 - Beta",
        "Intended Audience :: Developers",
        "License :: OSI Approved :: MIT License",
        "Programming Language :: Python :: 3",
        "Programming Language :: Python :: 3.8",
        "Programming Language :: Python :: 3.9",
        "Programming Language :: Python :: 3.10",
        "Programming Language :: Python :: 3.11",
    ],
)