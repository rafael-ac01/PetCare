
package com.petcare.service;

import com.petcare.model.Mascota;
import com.petcare.repository.MascotaRepository;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public class MascotaService {

    private final MascotaRepository repository;

    public MascotaService(MascotaRepository repository) {
        this.repository = repository;
    }

    // Obtener todas las mascotas
    public List<Mascota> listar() {
        return repository.findAll();
    }

    // Buscar una mascota por su ID
    public Mascota buscar(Long id) {
        return repository.findById(id)
                .orElseThrow(() ->
                    new RuntimeException("Mascota no encontrada"));
    }

    // Registrar una mascota
    public Mascota guardar(Mascota mascota) {
        return repository.save(mascota);
    }

    // Actualizar una mascota
    public Mascota actualizar(Long id, Mascota datos) {

        Mascota mascota = buscar(id);

        mascota.setNombre(datos.getNombre());
        mascota.setEspecie(datos.getEspecie());
        mascota.setRaza(datos.getRaza());

        return repository.save(mascota);
    }

    // Eliminar una mascota
    public void eliminar(Long id) {
        Mascota mascota = buscar(id);
        repository.delete(mascota);
    }
}
