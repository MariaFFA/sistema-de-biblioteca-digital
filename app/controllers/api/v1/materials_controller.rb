class Api::V1::MaterialsController < Api::V1::BaseController
  def create
    material_type = material_params[:type]&.safe_constantize
    
    unless [Book, Article, Video].include?(material_type)
      render json: { errors: "Tipo de material inválido. Deve ser 'Book', 'Article' ou 'Video'." },
             status: :unprocessable_entity
      return
    end

    @material = material_type.new(material_params.except(:type))
    @material.user = current_user

    if @material.save
      render json: @material, status: :created
    else
      render json: { errors: @material.errors.full_messages },
             status: :unprocessable_entity
    end
  end

  private

  def material_params
    params.require(:material).permit(
      :type,              
      :title,
      :description,
      :status,
      :author_id,
      :author_type,
      :isbn,
      :numero_de_paginas,
      :doi,
      :duracao_minutos
    )
  end
end