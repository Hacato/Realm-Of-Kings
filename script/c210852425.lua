--Red-Eyes Knight of Dark Dragon
local s,id=GetID()
function s.initial_effect(c)
	--link summon
	Link.AddProcedure(c,aux.FilterBoolFunctionEx(Card.IsSetCard,0x3b),2,2)
	c:EnableReviveLimit()
    --Ritual
    local e1=Ritual.CreateProc({handler=c,lvtype=RITPROC_EQUAL,filter=s.ritfilter,extrafil=s.extrafil,customoperation=s.ritop,matfilter=s.forcedgroup,location=LOCATION_HAND|LOCATION_GRAVE,requirementfunc=Card.GetLevel,extratg=s.extratg})
    e1:SetType(EFFECT_TYPE_IGNITION)
    e1:SetCategory(CATEGORY_SPECIAL_SUMMON|CATEGORY_TOGRAVE)
    e1:SetRange(LOCATION_MZONE)
    e1:SetCountLimit(1,id)
    c:RegisterEffect(e1)
    --Burn
    local e2=Effect.CreateEffect(c)
    e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
    e2:SetCategory(CATEGORY_DAMAGE)
    e2:SetCode(EVENT_BATTLE_START)
    e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET|EFFECT_FLAG_DAMAGE_STEP)
    e2:SetRange(LOCATION_MZONE)
    e2:SetCountLimit(1)
    e2:SetCondition(s.damcon)
    e2:SetTarget(s.damtg)
    e2:SetOperation(s.damop)
    c:RegisterEffect(e2)
end
s.listed_series={0x3b}
function s.extratg(e,tp,eg,ep,ev,re,r,rp,chk)
    Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_DECK)
end
function s.ritfilter(c)
    return c:IsRace(RACE_DRAGON) and c:IsRitualMonster() and (not c:IsLocation(LOCATION_GRAVE) or not c:IsHasEffect(EFFECT_NECRO_VALLEY))
end
function s.extrafil(e,tp,eg,ep,ev,re,r,rp,chk)
    return Duel.GetMatchingGroup(s.forcedgroup,tp,LOCATION_DECK,0,nil,e,tp)
end
function s.forcedgroup(c,e,tp)
    return c:IsControler(tp) and c:IsLocation(LOCATION_DECK) and c:IsSetCard(SET_RED_EYES)
        and c:IsMonster() and c:HasLevel() and c:IsAbleToGrave() and c:IsAbleToGraveAsCost()
end
function s.ritop(mat,e,tp,eg,ep,ev,re,r,rp,tc)
    tc:SetMaterial(mat)
    local ct=#mat
    Duel.SendtoGrave(mat,REASON_EFFECT|REASON_MATERIAL|REASON_RITUAL)
    if mat:FilterCount(Card.IsLocation,nil,LOCATION_GRAVE)~=ct then return end
    Duel.BreakEffect()
    if Duel.SpecialSummon(tc,SUMMON_TYPE_RITUAL,tp,tp,false,true,POS_FACEUP)>0 then tc:CompleteProcedure() end
end
function s.damcon(e,tp,eg,ep,ev,re,r,rp)
    return Duel.GetAttacker()==e:GetHandler() and Duel.GetAttackTarget()~=nil
end
function s.damfilter(c)
    return c:IsFaceup() and c:IsMonster()
end
function s.damamount(c)
    return math.max(c:GetBaseAttack(),0)
end
function s.damtg(e,tp,eg,ep,ev,re,r,rp,chk)
    local g=e:GetHandler():GetLinkedGroup():Filter(s.damfilter,nil)
    if chk==0 then return g:GetSum(s.damamount)>0 end
    Duel.SetTargetPlayer(1-tp)
    Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,g:GetSum(s.damamount)//2)
end
function s.damop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if c:IsRelateToEffect(e) and c:IsFaceup() then
        local g=c:GetLinkedGroup():Filter(s.damfilter,nil)
        Duel.Damage(1-tp,g:GetSum(s.damamount)//2,REASON_EFFECT)
    end
end
