--Omnitrix Recalibration
local s,id=GetID()
local SET_OMNI=0x707
s.listed_series={SET_OMNI}
function s.initial_effect(c)
    --Change between Rank 4 alien forms by Xyz Summoning, preserving the existing materials.
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
    e1:SetType(EFFECT_TYPE_ACTIVATE)
    e1:SetCode(EVENT_FREE_CHAIN)
    e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
    e1:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
    e1:SetTarget(s.xyztg)
    e1:SetOperation(s.xyzop)
    c:RegisterEffect(e1)
end
function s.xyzfilter(c,e,tp,mc)
    return c:IsType(TYPE_XYZ) and c:IsRank(4) and c:IsSetCard(SET_OMNI)
        and not c:IsCode(mc:GetCode())
        and mc:IsCanBeXyzMaterial(c,tp)
        and Duel.GetLocationCountFromEx(tp,tp,mc,c)>0
        and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_XYZ,tp,false,false)
end
function s.matfilter(mc,e,tp)
    if not (mc:IsFaceup() and mc:IsControler(tp) and mc:IsType(TYPE_XYZ) and mc:IsRank(4) and mc:IsSetCard(SET_OMNI)) then return false end
    local pg=aux.GetMustBeMaterialGroup(tp,Group.FromCards(mc),tp,nil,nil,REASON_XYZ)
    return (#pg==0 or (#pg==1 and pg:IsContains(mc)))
        and Duel.IsExistingMatchingCard(s.xyzfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,mc)
end
function s.xyztg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
    if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and s.matfilter(chkc,e,tp) end
    if chk==0 then return Duel.IsExistingTarget(s.matfilter,tp,LOCATION_MZONE,0,1,nil,e,tp) end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
    Duel.SelectTarget(tp,s.matfilter,tp,LOCATION_MZONE,0,1,1,nil,e,tp)
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
function s.xyzop(e,tp,eg,ep,ev,re,r,rp)
    --The restriction applies after this effect resolves, not retroactively.
    local c=e:GetHandler()
    local re=Effect.CreateEffect(c)
    re:SetType(EFFECT_TYPE_FIELD)
    re:SetProperty(EFFECT_FLAG_PLAYER_TARGET|EFFECT_FLAG_CLIENT_HINT)
    re:SetDescription(aux.Stringid(id,1))
    re:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
    re:SetTargetRange(1,0)
    re:SetTarget(function(_,sc) return sc:IsLocation(LOCATION_EXTRA) and not (sc:IsSetCard(SET_OMNI) and sc:IsType(TYPE_XYZ)) end)
    re:SetReset(RESET_PHASE|PHASE_END)
    Duel.RegisterEffect(re,tp)
    aux.addTempLizardCheck(c,tp,function(_,sc) return not (sc:IsOriginalSetCard(SET_OMNI) and sc:IsOriginalType(TYPE_XYZ)) end)
    local mc=Duel.GetFirstTarget()
    if not (mc and mc:IsRelateToEffect(e) and mc:IsFaceup() and not mc:IsImmuneToEffect(e) and s.matfilter(mc,e,tp)) then return end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
    local sc=Duel.SelectMatchingCard(tp,s.xyzfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp,mc):GetFirst()
    if not sc then return end
    sc:SetMaterial(Group.FromCards(mc))
    --Passing false retains and transfers every existing material (including the Omnitrix).
    Duel.Overlay(sc,mc,false)
    if Duel.SpecialSummon(sc,SUMMON_TYPE_XYZ,tp,tp,false,false,POS_FACEUP)>0 then
        sc:CompleteProcedure()
    end
end
