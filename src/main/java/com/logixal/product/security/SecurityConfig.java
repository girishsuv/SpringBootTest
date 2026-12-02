package com.logixal.product.security;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.config.annotation.web.configurers.AbstractHttpConfigurer;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.authentication.UsernamePasswordAuthenticationFilter;

import lombok.RequiredArgsConstructor;

@Configuration
@EnableWebSecurity
@RequiredArgsConstructor
public class SecurityConfig {
    private final JwtAuthenticationFilter jwtAuthenticationFilter;

    @Bean
    public SecurityFilterChain securityFilterChain(HttpSecurity http) throws Exception {
        http
            .csrf(AbstractHttpConfigurer::disable)
            .sessionManagement(session -> session.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
            .authorizeHttpRequests(auth -> auth
                .requestMatchers("/api/user/**", "/api/v1/products/show","/api/v1/products/**","/api/v1/creditprovider/**","/webjars/**").permitAll()
                .anyRequest().authenticated()
            )
            .addFilterBefore(jwtAuthenticationFilter, UsernamePasswordAuthenticationFilter.class);

        return http.build();
    }
}
/*Hi Gaurav, I was thinking if we can build a system which is similar to terafina for account opening but that would be placed in branch a physical hardware, where it would work like

If i ask via voice i wish to open an account, the system would respond via speech what account would you like to open then i would reply Savings, and would ask which saving product has highest rate of interest, it would then lookup in the rag and reply about the product, then it would ask the details of the customer it would notedown all the details using speech, and once customer confirms it would do the KYC in the background calling java, and if everything is good it will send the request in the background and open the accounts.

During the start to use a RAG, text to speech and speech to text we dont need investment, i can just use a spare mobile which i already have, i have to alteast do the research if its feasible to build such system with limited cost and all the inferencing will be local, we would not be sending the data to claude or google for processing. what i would need is time for research, if the insurance product is urgent then i will work on that.

This device can also work along side with terafina application.

The main problem is i am not sure how much time it would take for me, but we can spend 5 days a see the progress if its not working out we can stop the work.

I have already build a mobile app for home automation that takes voice commands understand it and send data to esp32 for switching on and off relays

example. if "i say its too dark in here" it understands and send LIGHT_ON to esp32,and that is 100% running locally on my mobile using VOSK and gemma. */
