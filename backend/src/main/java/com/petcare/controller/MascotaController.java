
package com.petcare.controller;

import com.petcare.model.Mascota;
import com.petcare.service.MascotaService;

import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/mascotas")
@CrossOrigin(origins = "*")
public class MascotaController {

    private final MascotaService service;

    public MascotaController(MascotaService service) {
        this.service = service;
    }

    // Consultar todas las mascotas
    @GetMapping
    public List<Mascota> listar() {
        return service.listar();
    }

    // Consultar una mascota por ID
    @GetMapping("/{id}")
    public Mascota buscar(@PathVariable Long id) {
        return service.buscar(id);
    }

    // Registrar una mascota
    @PostMapping
    public Mascota guardar(@RequestBody Mascota mascota) {
        return service.guardar(mascota);
    }

    // Actualizar una mascota
    @PutMapping("/{id}")
    public Mascota actualizar(
            @PathVariable Long id,
            @RequestBody Mascota mascota) {

        return service.actualizar(id, mascota);
    }

    // Eliminar una mascota
    @DeleteMapping("/{id}")
    public ResponseEntity<Void> eliminar(@PathVariable Long id) {

        service.eliminar(id);

        return ResponseEntity.noContent().build();
    }
}
