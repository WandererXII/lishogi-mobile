// SFNN without PSQT architecture
// PSQTを持たないSFNNの入力特徴量とネットワーク構造。

#ifndef NNUE_SFNN_KA2_4096_8_64_PROGRESS8_H_INCLUDED
#define NNUE_SFNN_KA2_4096_8_64_PROGRESS8_H_INCLUDED

#include <string>

#include "../features/feature_set.h"
#include "../features/k.h"
#include "../features/a2.h"
#include "sfnn_network.h"

namespace YaneuraOu::Eval::NNUE {

// Input features used in evaluation function
// 評価関数で用いる入力特徴量

    using RawFeatures = Features::FeatureSet<Features::K, Features::A2>;

    // Number of input feature dimensions after conversion
    // 変換後の入力特徴量の次元数
    constexpr IndexType kTransformedFeatureDimensions = 4096;

    

    // Number of networks stored in the evaluation file
    constexpr int LayerStacks = 8;

    #define NNUE_SFNN_HAND_BUCKETS 1
    #define NNUE_SFNN_HAND_BUCKET_TYPE 0
    #define NNUE_SFNN_KING_BUCKETS 1
    #define NNUE_SFNN_KING_BUCKET_TYPE 0
    #define NNUE_SFNN_PROGRESS_BUCKETS 8

    // Number of groups for the first affine layer of SFNN.
    // common+shard fc_0でのみ2以上になる。
    constexpr IndexType kHidden1GroupCount = 1;

    // common+shard fc_0 settings. kHidden1ShardDimensions is per shard.
    constexpr bool kHidden1UsesCommonShard = false;
    constexpr IndexType kHidden1CommonDimensions = 0;
    constexpr IndexType kHidden1ShardDimensions = 0;

    // 各層の次元数
    constexpr IndexType kInputDims   = kTransformedFeatureDimensions;
    constexpr IndexType kHidden1Dims = 8;
    constexpr bool kUseShortcut = false;
    constexpr IndexType kHidden1OutputDims = kHidden1Dims + (kUseShortcut ? 1 : 0);
    constexpr IndexType kHidden2Dims = 64;                              

    

    using Fc0Layer = Layers::AffineTransformSparseInput<kInputDims, kHidden1OutputDims>;
    using NetworkBase = SfnnNetwork<Fc0Layer, kInputDims, kHidden1Dims, kHidden2Dims, kUseShortcut>;

    struct NetworkArchitecture : NetworkBase {
        static std::string GetStructureString() {
            return "SFNN_KA2_4096_8_64_PROGRESS8";
        }
    };

} // namespace YaneuraOu::Eval::NNUE

#endif // NNUE_SFNN_KA2_4096_8_64_PROGRESS8_H_INCLUDED
