////////////////////////////////////////////////////////////////////////////////
// paramlist.h
// Author   : Bastien BOURINEAU
// Start Date : January 21, 2012
////////////////////////////////////////////////////////////////////////////////
/*********************************************************************************
*                                        *
*   This program is free software; you can redistribute it and/or modify     *
*   it under the terms of the GNU Lesser General Public License as published by  *
*   the Free Software Foundation; either version 2 of the License, or      *
*   (at your option) any later version.                      *
*                                        *
**********************************************************************************/
////////////////////////////////////////////////////////////////////////////////
// Port to 3D Studio Max - Modified original version
// Author	      : Doug Perkowski - OC3 Entertainment, Inc.
// From work of : Francesco Giordana
// Start Date   : December 10th, 2007
////////////////////////////////////////////////////////////////////////////////

#ifndef PARAMLIST_H
#define PARAMLIST_H

#include "ExPrerequisites.h"
#include <Ogre.h>
#include <OgreMeshSerializer.h>
#include <OgreSkeletonSerializer.h>

namespace EasyOgreExporter
{
	class ExSubEntity;

	typedef enum
	{
		TS_TEXCOORD,
		TS_TANGENT
	} TangentSemantic;

	typedef enum
	{
		SHADER_NONE,
		SHADER_BUMP,
    SHADER_ALL,
    SHADER_ALL_MULTI
	} ShaderMode;

	typedef enum
	{
    TOGRE_LASTEST,
    TOGRE_1_10,
		TOGRE_1_8,
		TOGRE_1_7,
    TOGRE_1_4,
    TOGRE_1_0
	} OgreTarget;

	/***** Class ParamList *****/
	class ParamList
	{
	public:
		// class members
		bool exportMesh, exportMaterial, exportCameras, exportLights, lightingOff, exportAll,
			exportVertNorm, exportVertCol, exportSkeleton, exportSkelAnims, exportVertAnims, exportPoses, 
			useSharedGeom, copyTextures, tangentsSplitMirrored, tangentsSplitRotated, tangentsUseParity, 
			buildTangents, buildEdges, resampleAnims, yUpAxis, exportScene, generateLOD, convertToDDS, enableLogs;

		float lum;	// Length Unit Multiplier

		std::string outputDir, meshOutputDir, materialOutputDir, programOutputDir, texOutputDir, sceneFilename, resPrefix;

		std::vector<std::string> writtenMaterials;

		TangentSemantic tangentSemantic;

    OgreTarget meshVersion;

    ShaderMode exportProgram;

		std::vector<INode*> currentRootJoints;

    unsigned int maxTextureSize;

    int maxMipmaps;
    int resampleStep;

		// constructor
		ParamList()	{
			lum = 1.0f;
			exportMesh = true;
			exportMaterial = true;
      exportProgram = SHADER_BUMP;
			exportSkeleton = true;
			exportSkelAnims = true;
			exportVertAnims = true;
			exportPoses = true;
			exportCameras = true;
      exportLights = true;
			exportAll = true;
			exportVertNorm = true;
			exportVertCol = true;
      lightingOff = false;
			useSharedGeom = false;
			copyTextures = true;

      convertToDDS = false;
      maxTextureSize = 2048;
      maxMipmaps = -1;
      resampleAnims = false;
      resampleStep = 1;
      generateLOD = false;

      outputDir = "";
      meshOutputDir = "";
      materialOutputDir = "";
      programOutputDir = "";
      texOutputDir = "";
      sceneFilename = "";
      resPrefix = "";
		  
			buildEdges = true;
			buildTangents = true;
			tangentsSplitMirrored = false;
			tangentsSplitRotated = false;
			tangentsUseParity = false;
			tangentSemantic = TS_TANGENT;
			currentRootJoints.clear();
			yUpAxis = true;
			exportScene = true;
      enableLogs = true;

      meshVersion = TOGRE_LASTEST;
		}

		ParamList& operator=(ParamList& source)	
		{
			lum = source.lum;
			exportMesh = source.exportMesh;
			exportMaterial = source.exportMaterial;
      exportProgram = source.exportProgram;
			exportSkeleton = source.exportSkeleton;
			exportSkelAnims = source.exportSkelAnims;
			exportVertAnims = source.exportVertAnims;
			exportPoses = source.exportPoses;
			exportCameras = source.exportCameras;
      exportLights = source.exportLights;
			exportAll = source.exportAll;
			exportVertNorm = source.exportVertNorm;
			exportVertCol = source.exportVertCol;
			useSharedGeom = source.useSharedGeom;
			copyTextures = source.copyTextures;
      lightingOff = source.lightingOff;

      convertToDDS = source.convertToDDS;
      maxTextureSize = source.maxTextureSize;
      maxMipmaps = source.maxMipmaps;
      resampleAnims = source.resampleAnims;
      resampleStep = source.resampleStep;
      generateLOD = source.generateLOD;
     
      outputDir = source.outputDir;
			meshOutputDir = source.meshOutputDir;
      materialOutputDir = source.materialOutputDir;
      programOutputDir = source.programOutputDir;
			texOutputDir = source.texOutputDir;
      sceneFilename = source.sceneFilename;
      resPrefix = source.resPrefix;
      			
			buildEdges = source.buildEdges;
			buildTangents = source.buildTangents;
			tangentsSplitMirrored = source.tangentsSplitMirrored;
			tangentsSplitRotated = source.tangentsSplitRotated;
			tangentsUseParity = source.tangentsUseParity;
			tangentSemantic = source.tangentSemantic;
			yUpAxis = source.yUpAxis;
			exportScene = source.exportScene;
      meshVersion = source.meshVersion;
      enableLogs = source.enableLogs;

			return *this;
		}

		// destructor
		~ParamList()
    {
		}

    std::string getOgreVersionName()
    {
      switch(meshVersion)
      {
        case TOGRE_LASTEST:
          return "Latest version";

        case TOGRE_1_10:
          return "1.10";

		    case TOGRE_1_8:
          return "1.8";

        case TOGRE_1_7:
          return "1.7";

        case TOGRE_1_4:
          return "1.4";

        case TOGRE_1_0:
          return "1.0";

        default:
          return "1.8";
      }
    }

    Ogre::MeshVersion getOgreVersion()
    {
      switch(meshVersion)
      {
        case TOGRE_LASTEST:
          return Ogre::MESH_VERSION_LATEST;

        case TOGRE_1_10:
          return Ogre::MESH_VERSION_1_10;

		    case TOGRE_1_8:
          return Ogre::MESH_VERSION_1_8;

        case TOGRE_1_7:
          return Ogre::MESH_VERSION_1_7;

        case TOGRE_1_4:
          return Ogre::MESH_VERSION_1_4;

        case TOGRE_1_0:
          return Ogre::MESH_VERSION_1_0;

        default:
          return Ogre::MESH_VERSION_LATEST;
      }
    }

    Ogre::SkeletonVersion getSkeletonVersion()
    {
      switch(meshVersion)
      {
        case TOGRE_LASTEST:
          return Ogre::SKELETON_VERSION_LATEST;

        case TOGRE_1_10:
          return Ogre::SKELETON_VERSION_1_8;

		    case TOGRE_1_8:
          return Ogre::SKELETON_VERSION_1_8;

        case TOGRE_1_7:
          return Ogre::SKELETON_VERSION_1_0;

        case TOGRE_1_4:
          return Ogre::SKELETON_VERSION_1_0;

        case TOGRE_1_0:
          return Ogre::SKELETON_VERSION_1_0;

        default:
          return Ogre::SKELETON_VERSION_LATEST;
      }
    }

	};

};	//end namespace

#endif
