package com.petcare.service;

import com.petcare.exception.RecursoNoEncontradoException;
import com.petcare.model.Mascota;
import com.petcare.repository.CitaRepository;
import com.petcare.repository.MascotaRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
public class MascotaService {

    private final MascotaRepository repository;
    private final CitaRepository citaRepository;

    public MascotaService(MascotaRepository repository, CitaRepository citaRepository) {
        this.repository = repository;
        this.citaRepository = citaRepository;
    }

    public List<Mascota> listar() {
        return repository.findAll();
    }

    public Mascota buscar(Long id) {
        return repository.findById(id)
                .orElseThrow(() -> new RecursoNoEncontradoException("Mascota no encontrada"));
    }

    public Mascota guardar(Mascota mascota) {
        mascota.setId(null);
        return repository.save(mascota);
    }

    public Mascota actualizar(Long id, Mascota datos) {
        Mascota mascota = buscar(id);

        mascota.setNombre(datos.getNombre());
        mascota.setEspecie(datos.getEspecie());
        mascota.setRaza(datos.getRaza());
        mascota.setFechaNacimiento(datos.getFechaNacimiento());
        mascota.setPeso(datos.getPeso());
        mascota.setSexo(datos.getSexo());
        mascota.setDescripcion(datos.getDescripcion());

        return repository.save(mascota);
    }

    @Transactional
    public void eliminar(Long id) {
        Mascota mascota = buscar(id);
        citaRepository.deleteByMascotaId(id);
        repository.delete(mascota);
    }
}