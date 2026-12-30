# Stage 1: Compile Java 8 sources against Tomcat 8.5 Servlet API & WEB-INF/lib jars
FROM tomcat:8.5-jdk8 AS builder

WORKDIR /app
COPY src/main/java /app/src/main/java
COPY src/main/webapp /app/src/main/webapp

RUN mkdir -p /app/build/classes /app/build/ROOT/WEB-INF/classes \
    && CP="/usr/local/tomcat/lib/servlet-api.jar" \
    && for jar in /app/src/main/webapp/WEB-INF/lib/*.jar; do \
         if [ -f "$jar" ]; then CP="$CP:$jar"; fi; \
       done \
    && find /app/src/main/java -name "*.java" > /app/sources.txt \
    && javac -source 8 -target 8 -encoding UTF-8 -cp "$CP" -d /app/build/classes @/app/sources.txt \
    && cp -r /app/src/main/webapp/* /app/build/ROOT/ \
    && cp -r /app/build/classes/* /app/build/ROOT/WEB-INF/classes/

# Stage 2: Runtime image serving SideQuest at / (ROOT)
FROM tomcat:8.5-jdk8

ENV UPLOAD_DIR=/data/uploads/posts
ENV CATALINA_OPTS="-Dfile.encoding=UTF-8 -Duser.timezone=Asia/Kolkata"

RUN rm -rf /usr/local/tomcat/webapps/ROOT \
    && mkdir -p /data/uploads/posts

COPY --from=builder /app/build/ROOT /usr/local/tomcat/webapps/ROOT

EXPOSE 8080

CMD ["catalina.sh", "run"]
